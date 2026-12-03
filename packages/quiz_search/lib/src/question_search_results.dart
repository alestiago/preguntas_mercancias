import 'package:equatable/equatable.dart';

import 'highlighted_text.dart';

/// One page of search results, best first.
final class QuestionSearchResults extends Equatable {
  QuestionSearchResults({
    required Iterable<QuestionSearchHit> hits,
    required this.hasMore,
  }) : hits = List.unmodifiable(hits);

  /// A page without hits, such as the answer to an empty query.
  static final empty = QuestionSearchResults(hits: const [], hasMore: false);

  final List<QuestionSearchHit> hits;

  /// Whether the next page has more hits.
  final bool hasMore;

  @override
  List<Object?> get props => [hits, hasMore];
}

/// A question that matched, with the matching words marked.
///
/// It names the question by code. The catalog (`QuestionCatalog.byCode`) gives
/// the question itself.
final class QuestionSearchHit extends Equatable {
  const QuestionSearchHit({
    required this.questionCode,
    required this.prompt,
    this.reference,
  });

  final String questionCode;

  /// The prompt, or the part of it around the matches when it is long.
  final HighlightedText prompt;

  /// The legal reference, when the query matched it.
  final HighlightedText? reference;

  @override
  List<Object?> get props => [questionCode, prompt, reference];
}
