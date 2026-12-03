import 'package:quiz_questions/quiz_questions.dart';

import '../../l10n/app_localizations.dart';

/// "30 preguntas · corrección al final".
String describeExamSettings(
  AppLocalizations localizations, {
  required int questionCount,
  required ExamFeedback feedback,
}) {
  return localizations.examSettingsSummary(
    localizations.examQuestionCount(questionCount),
    switch (feedback) {
      ImmediateExamFeedback() => localizations.examFeedbackImmediateShort,
      EndOfExamFeedback() => localizations.examFeedbackEndOfExamShort,
    },
  );
}
