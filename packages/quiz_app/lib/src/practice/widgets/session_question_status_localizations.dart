import '../../../l10n/app_localizations.dart';
import '../session/practice_question_policy.dart';

extension SessionQuestionStatusLocalizations on SessionQuestionStatus {
  /// With [showsResult] false, an answered question only says it was answered.
  String localizedLabel(AppLocalizations l10n, {bool showsResult = true}) {
    return switch (this) {
      SessionQuestionStatus.unanswered => l10n.practiceSummaryUnanswered,
      _ when !showsResult => l10n.answeredQuestionStatus,
      SessionQuestionStatus.correct => l10n.correctAnswerFeedbackTitle,
      SessionQuestionStatus.incorrect => l10n.incorrectAnswerFeedbackTitle,
    };
  }
}
