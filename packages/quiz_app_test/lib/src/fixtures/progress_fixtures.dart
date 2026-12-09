part of 'quiz_app_fixtures.dart';

QuestionAnswerRecord _answerRecord(
  Question question, {
  bool correct = true,
  QuestionOption? selectedOption,
  DateTime? answeredAt,
  int? examSessionId,
}) {
  return QuestionAnswerRecord(
    questionCode: question.code,
    section: question.section,
    selectedOption:
        selectedOption ??
        (correct ? question.correctOption : _wrongOptionFor(question)),
    correctOption: question.correctOption,
    answeredAt: answeredAt,
    examSessionId: examSessionId,
  );
}

QuestionProgress _progress(
  Question question, {
  bool correct = true,
  int? correctAttempts,
  int? incorrectAttempts,
  DateTime? answeredAt,
}) {
  final at = answeredAt ?? DateTime.utc(2026);
  final corrects = correctAttempts ?? (correct ? 1 : 0);
  final incorrects = incorrectAttempts ?? (correct ? 0 : 1);
  return QuestionProgress(
    questionCode: question.code,
    section: question.section,
    lastSelectedOption: correct
        ? question.correctOption
        : _wrongOptionFor(question),
    correctOption: question.correctOption,
    lastAnswerWasCorrect: correct,
    attempts: corrects + incorrects,
    correctAttempts: corrects,
    incorrectAttempts: incorrects,
    firstAnsweredAt: at,
    lastAnsweredAt: at,
  );
}
