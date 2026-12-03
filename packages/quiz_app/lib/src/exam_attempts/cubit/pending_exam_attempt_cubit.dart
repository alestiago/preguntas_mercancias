import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';

/// Watches the bank's simulacro in progress, or null when there is none
/// (ADR 0009).
///
/// A failure to read it is reported and shows as none: it must never keep
/// the user from studying.
final class PendingExamAttemptCubit extends Cubit<ExamAttemptRecord?> {
  PendingExamAttemptCubit({required this.questionProgressStore}) : super(null) {
    _subscription = questionProgressStore.watchExamAttempt().listen(
      emit,
      onError: (Object error, StackTrace stackTrace) {
        addError(error, stackTrace);
        emit(null);
      },
    );
  }

  final QuestionProgressStore questionProgressStore;
  late final StreamSubscription<ExamAttemptRecord?> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
