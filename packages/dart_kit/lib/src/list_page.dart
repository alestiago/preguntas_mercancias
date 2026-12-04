import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// The first [items] of a longer list, and whether more follow.
///
/// A list that grows a page at a time asks again for a longer prefix instead
/// of the next page, so items inserted at the start don't shift the pages.
@immutable
final class ListPage<T> extends Equatable {
  ListPage({required Iterable<T> items, required this.hasMore})
    : items = List.unmodifiable(items);

  /// A page of the first [limit] of [items], where [items] may hold one more
  /// to tell that more follow: read `limit + 1` rows, then pass them here.
  factory ListPage.fromPrefix(List<T> items, {required int limit}) {
    return ListPage(items: items.take(limit), hasMore: items.length > limit);
  }

  final List<T> items;
  final bool hasMore;

  @override
  List<Object?> get props => [items, hasMore];
}
