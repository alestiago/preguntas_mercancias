import 'package:bloc/bloc.dart';
import 'package:exam_repository/exam_repository.dart';

import '../../shared/state/stream_watching.dart';

/// The bank's simulacro in progress, or null when there is none (ADR 0009):
/// watched for the cards that show it, and read or discarded for the screens
/// that start another. The app provides one for every screen.
///
/// A failure to read it is reported and shows as none: it must never keep
/// the user from studying.
final class PendingExamAttemptCubit extends Cubit<ExamAttemptRecord?>
    with StreamWatching {
  PendingExamAttemptCubit({required this.examRepository}) : super(null) {
    listenTo(
      examRepository.watchExamAttempt(),
      onData: emit,
      onError: (_) => emit(null),
    );
  }

  final ExamRepository examRepository;

  /// The simulacro in progress as saved now, for a new one about to replace
  /// it. Null when there is none, or when it can't be read: then nothing can
  /// be shown to discard, and the new simulacro replaces it when it is saved.
  Future<ExamAttemptRecord?> loadForReplacing() async {
    try {
      return await examRepository.loadExamAttempt();
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      return null;
    }
  }

  /// Discards [attempt]. Its answers stay. A failure is reported, not
  /// thrown: the next simulacro saved replaces it anyway.
  Future<void> discard(ExamAttemptRecord attempt) async {
    try {
      await examRepository.discardExamAttempt(attempt.id);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }
}
