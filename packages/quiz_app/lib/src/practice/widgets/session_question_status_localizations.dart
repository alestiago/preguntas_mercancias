import '../../../l10n/app_localizations.dart';
import '../session/practice_question_policy.dart';

extension SessionQuestionStatusLocalizations on SessionQuestionStatus {
  /// With [showsResult] false, an answered question only says it was answered.
  String localizedLabel(
    AppLocalizations localizations, {
    bool showsResult = true,
  }) {
    return switch (this) {
      SessionQuestionStatus.unanswered =>
        localizations.practiceSummaryUnanswered,
      _ when !showsResult => localizations.answeredQuestionStatus,
      SessionQuestionStatus.correct => localizations.correctAnswerFeedbackTitle,
      SessionQuestionStatus.incorrect =>
        localizations.incorrectAnswerFeedbackTitle,
    };
  }
}
