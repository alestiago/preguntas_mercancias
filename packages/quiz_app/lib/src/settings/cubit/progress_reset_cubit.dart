import 'package:exam_repository/exam_repository.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

import '../../shared/state/action_cubit.dart';

/// Clears the bank's answers, progress and simulacros. A repeated
/// confirmation while one clear runs is ignored on purpose: it must not issue
/// another destructive write.
///
/// They live in two places, so it clears both: work across repositories
/// belongs to a BLoC (ADR 0011). Each clear can run again, so a reset that
/// fails halfway is finished by trying again.
final class ProgressResetCubit extends ActionCubit {
  ProgressResetCubit({
    required this.studyProgressRepository,
    required this.examRepository,
  });

  final StudyProgressRepository studyProgressRepository;
  final ExamRepository examRepository;

  Future<bool> reset() => run(() async {
    await examRepository.clear();
    await studyProgressRepository.clear();
  });
}
