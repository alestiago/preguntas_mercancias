import 'package:equatable/equatable.dart';

/// One page of search results, best first.
final class SearchResults<Hit> extends Equatable {
  SearchResults({required Iterable<Hit> hits, required this.hasMore})
    : hits = List.unmodifiable(hits);

  /// A page without hits, such as the answer to an empty query.
  const SearchResults.empty() : hits = const [], hasMore = false;

  final List<Hit> hits;

  /// Whether the next page has more hits.
  final bool hasMore;

  @override
  List<Object?> get props => [hits, hasMore];
}
