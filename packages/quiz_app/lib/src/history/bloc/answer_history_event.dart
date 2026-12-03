part of 'answer_history_bloc.dart';

@immutable
sealed class AnswerHistoryEvent {
  const AnswerHistoryEvent();
}

final class AnswerHistoryRetried extends AnswerHistoryEvent {
  const AnswerHistoryRetried();
}

final class AnswerHistoryMoreRequested extends AnswerHistoryEvent {
  const AnswerHistoryMoreRequested();
}

/// Shows only the incorrect answers, or all of them again.
final class AnswerHistoryFilterChanged extends AnswerHistoryEvent {
  const AnswerHistoryFilterChanged({required this.onlyIncorrect});

  final bool onlyIncorrect;
}

final class _AnswerHistoryObservationRequested extends AnswerHistoryEvent {
  const _AnswerHistoryObservationRequested(this.limit);

  final int limit;
}
