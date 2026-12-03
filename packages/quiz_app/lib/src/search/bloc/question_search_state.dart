part of 'question_search_bloc.dart';

@immutable
sealed class QuestionSearchState extends Equatable {
  const QuestionSearchState();

  @override
  List<Object?> get props => const [];
}

/// The index is being built or checked, such as on the first search.
final class QuestionSearchPreparing extends QuestionSearchState {
  const QuestionSearchPreparing();
}

final class QuestionSearchPreparationFailure extends QuestionSearchState {
  const QuestionSearchPreparationFailure(this.error);

  final Object error;

  @override
  List<Object?> get props => [error];
}

enum QuestionSearchStatus {
  /// Nothing typed yet, or nothing worth searching for.
  idle,
  searching,
  done,
  failure,
}

final class QuestionSearchReady extends QuestionSearchState {
  QuestionSearchReady({
    this.text = '',
    this.section,
    this.status = QuestionSearchStatus.idle,
    Iterable<QuestionSearchMatch> matches = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
  }) : matches = List.unmodifiable(matches);

  final String text;

  /// The section searched in, or null for all of them.
  final String? section;

  final QuestionSearchStatus status;

  /// The matches loaded so far, best first. While [status] is
  /// [QuestionSearchStatus.searching], those of the previous search.
  final List<QuestionSearchMatch> matches;

  final bool hasMore;
  final bool isLoadingMore;

  QuestionSearchReady copyWith({
    String? text,
    String? Function()? section,
    QuestionSearchStatus? status,
    Iterable<QuestionSearchMatch>? matches,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return QuestionSearchReady(
      text: text ?? this.text,
      section: section == null ? this.section : section(),
      status: status ?? this.status,
      matches: matches ?? this.matches,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
    text,
    section,
    status,
    matches,
    hasMore,
    isLoadingMore,
  ];
}

/// A question the search found, with the matching words marked.
final class QuestionSearchMatch extends Equatable {
  const QuestionSearchMatch({
    required this.question,
    required this.prompt,
    this.reference,
  });

  final Question question;

  /// The prompt, or the part of it around the matches when it is long.
  final HighlightedText prompt;

  /// The legal reference, when the search matched it.
  final HighlightedText? reference;

  @override
  List<Object?> get props => [question, prompt, reference];
}
