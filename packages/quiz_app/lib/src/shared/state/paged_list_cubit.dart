import 'package:bloc/bloc.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'stream_watching.dart';

/// The loaded part of a list that grows a page at a time.
@immutable
final class PagedList<T> extends Equatable {
  PagedList({
    required Iterable<T> items,
    required this.hasMore,
    this.isLoadingMore = false,
  }) : items = List.unmodifiable(items);

  final List<T> items;
  final bool hasMore;
  final bool isLoadingMore;

  @override
  List<Object?> get props => [items, hasMore, isLoadingMore];
}

/// Watches a list a page at a time.
///
/// Asking for more watches a longer prefix rather than the next page, so
/// items added at the start don't shift the pages (docs/performance/R26.md).
final class PagedListCubit<T> extends Cubit<AsyncState<PagedList<T>>>
    with StreamWatching {
  /// Starts watching the first [pageSize] items of the list that `watch`
  /// gives for a limit.
  PagedListCubit({required this._watch, this.pageSize = 50})
    : assert(pageSize > 0),
      _limit = pageSize,
      super(AsyncLoading<PagedList<T>>()) {
    _listen();
  }

  final Stream<ListPage<T>> Function(int limit) _watch;

  /// How many items each page adds.
  final int pageSize;
  int _limit;

  /// Watches the list again, such as after a failure.
  void retry() {
    emit(AsyncLoading<PagedList<T>>());
    _listen();
  }

  /// Shows the next page. Requests while a page loads, or with nothing left,
  /// are ignored on purpose.
  void loadMore() {
    final list = state.valueOrNull;
    if (list == null || !list.hasMore || list.isLoadingMore) {
      return;
    }
    emit(
      AsyncState.data(
        PagedList(items: list.items, hasMore: true, isLoadingMore: true),
      ),
    );
    _limit += pageSize;
    _listen();
  }

  void _listen() {
    listenTo(
      _watch(_limit),
      onData: (page) => emit(
        AsyncState.data(PagedList(items: page.items, hasMore: page.hasMore)),
      ),
      onError: (error) => emit(AsyncState.failure(error)),
    );
  }
}
