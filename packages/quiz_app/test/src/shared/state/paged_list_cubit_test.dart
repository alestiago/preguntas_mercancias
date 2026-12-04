import 'dart:async';

import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/src/shared/state/paged_list_cubit.dart';

void main() {
  group(PagedListCubit, () {
    late _ControlledWatches watches;
    late PagedListCubit<int> cubit;

    setUp(() {
      watches = _ControlledWatches();
      cubit = PagedListCubit(watch: watches.watch, pageSize: 2);
    });

    tearDown(() async {
      watches.allowAllCancellations();
      await cubit.close();
      await watches.close();
    });

    PagedList<int>? list() => cubit.state.valueOrNull;

    test('starts loading the first page', () {
      expect(cubit.state, const AsyncLoading<PagedList<int>>());
      expect(watches.limits, [2]);
    });

    test('shows each page the watch emits', () async {
      watches.last.add(ListPage(items: [3, 2], hasMore: true));
      await waitUntil(() => list() != null);
      expect(list(), PagedList(items: [3, 2], hasMore: true));

      watches.last.add(ListPage(items: [4, 3], hasMore: true));
      await waitUntil(() => list()!.items.first == 4);
    });

    test('loads more by watching a longer prefix', () async {
      watches.last.add(ListPage(items: [3, 2], hasMore: true));
      await waitUntil(() => list() != null);

      cubit.loadMore();

      expect(list()!.isLoadingMore, isTrue);
      expect(list()!.items, [3, 2]);
      expect(watches.limits, [2, 4]);

      watches.last.add(ListPage(items: [3, 2, 1], hasMore: false));
      await waitUntil(() => list()!.items.length == 3);
      expect(list(), PagedList(items: [3, 2, 1], hasMore: false));
    });

    test('ignores requests for more while loading or with none left', () async {
      cubit.loadMore();
      expect(watches.limits, [2]);

      watches.last.add(ListPage(items: [3, 2], hasMore: true));
      await waitUntil(() => list() != null);
      cubit
        ..loadMore()
        ..loadMore();
      expect(watches.limits, [2, 4]);

      watches.last.add(ListPage(items: [3, 2, 1], hasMore: false));
      await waitUntil(() => list()!.items.length == 3);
      cubit.loadMore();
      expect(watches.limits, [2, 4]);
    });

    test('fails on a watch error, then retries', () async {
      final error = StateError('Disk error.');
      watches.last.addError(error);
      await waitUntil(() => cubit.state is AsyncFailure);
      expect(cubit.state, AsyncFailure<PagedList<int>>(error));

      cubit.retry();

      expect(cubit.state, const AsyncLoading<PagedList<int>>());
      expect(watches.limits, [2, 2]);
      watches.last.add(ListPage(items: const [], hasMore: false));
      await waitUntil(() => list() != null);
      expect(list()!.items, isEmpty);
    });

    test('drops the old watch before its cancellation completes', () async {
      final first = watches.last;
      first.add(ListPage(items: [3, 2], hasMore: true));
      await waitUntil(() => list() != null);

      cubit.loadMore();
      await waitUntil(() => first.cancellationStarted);

      expect(watches.activeCount, 1);
      watches.last.add(ListPage(items: [3, 2, 1], hasMore: false));
      await waitUntil(() => list()!.items.length == 3);

      // A late page of the old watch never replaces the new one.
      first.add(ListPage(items: const [], hasMore: false));
      await pumpEventQueue();
      expect(list()!.items, hasLength(3));
    });

    test('cancels the watch when closed', () async {
      watches.allowAllCancellations();
      await cubit.close();

      expect(watches.activeCount, 0);
    });
  });
}

/// Watches whose cancellation the test completes, to check their order.
final class _ControlledWatches {
  final List<_ControlledWatch> _watches = [];
  int activeCount = 0;

  List<int> get limits => [for (final watch in _watches) watch.limit];

  _ControlledWatch get last => _watches.last;

  Stream<ListPage<int>> watch(int limit) {
    late final _ControlledWatch watch;
    final controller = StreamController<ListPage<int>>(
      onListen: () => activeCount += 1,
      onCancel: () {
        activeCount -= 1;
        watch.cancellationStarted = true;
        return watch.allowCancellation.future;
      },
    );
    watch = _ControlledWatch(limit, controller);
    _watches.add(watch);
    return controller.stream;
  }

  void allowAllCancellations() {
    for (final watch in _watches) {
      if (!watch.allowCancellation.isCompleted) {
        watch.allowCancellation.complete();
      }
    }
  }

  Future<void> close() async {
    for (final watch in _watches) {
      await watch.controller.close();
    }
  }
}

final class _ControlledWatch {
  _ControlledWatch(this.limit, this.controller);

  final int limit;
  final StreamController<ListPage<int>> controller;
  final Completer<void> allowCancellation = Completer<void>();
  bool cancellationStarted = false;

  void add(ListPage<int> page) => controller.add(page);

  void addError(Object error) => controller.addError(error);
}
