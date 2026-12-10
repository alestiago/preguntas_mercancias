part of 'question_search_bloc.dart';

@immutable
sealed class QuestionSearchEvent {
  const QuestionSearchEvent();
}

/// The user typed in the search field. The search runs after a short pause.
final class QuestionSearchTextChanged extends QuestionSearchEvent {
  const QuestionSearchTextChanged(this.text);

  final String text;
}

/// The user picked a section, or all of them (null). Searches at once.
final class QuestionSearchSectionChanged extends QuestionSearchEvent {
  const QuestionSearchSectionChanged(this.section);

  final String? section;
}

final class QuestionSearchMoreRequested extends QuestionSearchEvent {
  const QuestionSearchMoreRequested();
}

/// Prepares the index again after it failed, or repeats a failed search.
final class QuestionSearchRetried extends QuestionSearchEvent {
  const QuestionSearchRetried();
}

final class _QuestionSearchPreparationRequested extends QuestionSearchEvent {
  const _QuestionSearchPreparationRequested();
}

final class _QuestionSearchRequested extends QuestionSearchEvent {
  const _QuestionSearchRequested({
    required this.number,
    this.afterPause = false,
    this.more = false,
  });

  /// Which request this is, counted by the bloc. Only the latest searches.
  final int number;

  /// Whether to wait [QuestionSearchBloc.typingPause] first, so that typing
  /// a word searches once.
  final bool afterPause;

  /// Whether to load the next page after the shown results.
  final bool more;
}
