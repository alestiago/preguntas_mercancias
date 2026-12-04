import 'package:bloc/bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';

import '../../shared/state/stream_watching.dart';

/// Watches the bank's simulacro in progress, or null when there is none
/// (ADR 0009).
///
/// A failure to read it is reported and shows as none: it must never keep
/// the user from studying.
final class PendingExamAttemptCubit extends Cubit<ExamAttemptRecord?>
    with StreamWatching {
  PendingExamAttemptCubit({required this.questionProgressStore}) : super(null) {
    listenTo(
      questionProgressStore.watchExamAttempt(),
      onData: emit,
      onError: (_) => emit(null),
    );
  }

  final QuestionProgressStore questionProgressStore;
}
