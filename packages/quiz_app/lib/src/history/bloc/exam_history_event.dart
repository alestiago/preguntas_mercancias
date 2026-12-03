part of 'exam_history_bloc.dart';

@immutable
sealed class ExamHistoryEvent {
  const ExamHistoryEvent();
}

final class ExamHistoryRetried extends ExamHistoryEvent {
  const ExamHistoryRetried();
}

final class ExamHistoryMoreRequested extends ExamHistoryEvent {
  const ExamHistoryMoreRequested();
}

final class _ExamHistoryObservationRequested extends ExamHistoryEvent {
  const _ExamHistoryObservationRequested(this.limit);

  final int limit;
}
