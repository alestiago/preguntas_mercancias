import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import 'exam_points_format.dart';

// How an exam's settings are rebuilt and described, wherever they are shown.

/// The exam [result] followed, rebuilt from the copy of its settings (ADR
/// 0008). The time limit, which settings don't copy, comes from the bank's
/// exam it names, when the app still has it.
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
    draw: settings.draw,
    timeLimit: bankExam?.timeLimit ?? const NoExamTimeLimit(),
    scoring: settings.scoring,
    termDefinitions: settings.termDefinitions,
  );
}

/// Whether [scoring] gives other than one point per correct answer, so its
/// points say more than the count of correct answers. Only then do results
/// show points (ADR 0008).
bool scoresInPoints(ExamScoring scoring) =>
    scoring != const PointsExamScoring();

/// What a saved exam was: "Examen oficial" or its preset's name, the search
/// it was drawn from, if any, and the rules that differ from the usual ones.
String describeExamResultSettings(
  AppLocalizations l10n,
  ExamResultSettings settings,
) {
  return [
    settings.presetName ?? l10n.officialExamName,
    if (settings.searchText case final text?)
      l10n.examHistorySearchOrigin(text),
    ...describeExamRules(l10n, scoring: settings.scoring, draw: settings.draw),
  ].join(' · ');
}

/// "30 preguntas · corrección al final", followed by the rules that differ
/// from the usual ones, such as "fallo −0,25".
String describeExamSettings(AppLocalizations l10n, ExamSpecification exam) {
  return [
    l10n.examSettingsSummary(
      l10n.examQuestionCount(exam.questionCount),
      switch (exam.feedback) {
        ImmediateExamFeedback() => l10n.examFeedbackImmediateShort,
        EndOfExamFeedback() => l10n.examFeedbackEndOfExamShort,
      },
    ),
    ...describeExamRules(l10n, scoring: exam.scoring, draw: exam.draw),
  ].join(' · ');
}

/// The rules that differ from drawing from every question and one point per
/// correct answer: "primero tus fallos", "acierto +2", "fallo −0,25",
/// "en blanco −0,1".
List<String> describeExamRules(
  AppLocalizations l10n, {
  required ExamScoring scoring,
  required ExamDraw draw,
}) {
  final PointsExamScoring(
    :correctPoints,
    :incorrectPoints,
    :unansweredPoints,
  ) = switch (scoring) {
    final PointsExamScoring points => points,
  };
  String signed(double points) => ExamPointsFormat.signed(l10n, points);
  return [
    ...switch (draw) {
      BalancedBySectionExamDraw() => const <String>[],
      UnansweredFirstExamDraw() => [l10n.examDrawUnansweredFirstShort],
      MistakesFirstExamDraw() => [l10n.examDrawMistakesFirstShort],
    },
    if (correctPoints != 1) l10n.examScoringCorrectShort(signed(correctPoints)),
    if (incorrectPoints != 0)
      l10n.examScoringIncorrectShort(signed(incorrectPoints)),
    if (unansweredPoints != 0)
      l10n.examScoringUnansweredShort(signed(unansweredPoints)),
  ];
}

/// A saved result's score: "24/30 (80%)" when it counts correct answers, or
/// "28,25 de 40 puntos (71%)" when its preset scores in points.
String describeExamResultScore(AppLocalizations l10n, ExamResultRecord result) {
  final percentage = (result.scoreRatio * 100).round();
  if (!scoresInPoints(result.settings.scoring)) {
    return l10n.scorePill(
      result.correctCount,
      result.questionCount,
      percentage,
    );
  }
  return l10n.examScoreResultPoints(
    ExamPointsFormat.total(l10n, result.points),
    ExamPointsFormat.total(l10n, result.maxPoints),
    percentage,
  );
}
