import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';

import '../core/search_results.dart';

/// One page of question search results, best first.
typedef QuestionSearchResults = SearchResults<QuestionSearchHit>;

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
  final SegmentedText prompt;

  /// The legal reference, when the query matched it.
  final SegmentedText? reference;

  @override
  List<Object?> get props => [questionCode, prompt, reference];
}
