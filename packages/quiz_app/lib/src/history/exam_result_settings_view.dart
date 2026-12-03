import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';

/// The exam [result] followed, rebuilt from the copy of its settings (ADR
/// 0008). Rules that settings don't copy come from the bank's exam it names,
/// when the app still has it.
ExamSpecification examOfResult(
  QuizAppConfiguration configuration,
  ExamResultRecord result,
) {
  return examFollowing(
    configuration,
    examId: result.examId,
    settings: result.settings,
  );
}

/// The exam [examId] with the copy of its [settings], as [examOfResult] does
/// for a result, also for a simulacro in progress.
ExamSpecification examFollowing(
  QuizAppConfiguration configuration, {
  required String examId,
  required ExamResultSettings settings,
}) {
  final bankExam = configuration.questionBank.exams
      .where((exam) => exam.id == examId)
      .firstOrNull;
  return ExamSpecification(
    id: examId,
    questionCount: settings.questionCount,
    feedback: settings.feedback,
    draw: bankExam?.draw ?? const BalancedBySectionExamDraw(),
    timeLimit: bankExam?.timeLimit ?? const NoExamTimeLimit(),
    scoring: bankExam?.scoring ?? const CountCorrectExamScoring(),
  );
}

/// What a saved exam was: "Examen oficial" or its preset's name, and the
/// search it was drawn from, if any.
String describeExamResultSettings(
  AppLocalizations localizations,
  ExamResultSettings settings,
) {
  return [
    settings.presetName ?? localizations.officialExamName,
    if (settings.searchText case final text?)
      localizations.examHistorySearchOrigin(text),
  ].join(' · ');
}
