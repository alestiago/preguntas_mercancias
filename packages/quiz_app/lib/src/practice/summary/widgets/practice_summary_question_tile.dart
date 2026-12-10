import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../shared/exam_points_format.dart';
import '../../session/practice_question_policy.dart' show SessionQuestionStatus;
import '../../widgets/session_question_status_badge.dart';
import '../practice_summary.dart';

/// One question of a result: how it ended and, unless it was right, the
/// correct answer.
class PracticeSummaryQuestionTile extends StatelessWidget {
  /// Finds the tile of the question [questionCode] in tests.
  @visibleForTesting
  static ValueKey<String> questionKey(String questionCode) =>
      ValueKey('summary-question-$questionCode');

  const PracticeSummaryQuestionTile({
    super.key,
    required this.question,
    this.scoring,
  });

  final PracticeSummaryQuestion question;

  /// When set, the tile shows the points the question added or took away,
  /// unless it changed nothing. Null to show no points.
  final ExamScoring? scoring;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = question.isCorrect
        ? SessionQuestionStatus.correct
        : question.isAnswered
        ? SessionQuestionStatus.incorrect
        : SessionQuestionStatus.unanswered;
    final code = switch (status) {
      SessionQuestionStatus.unanswered =>
        '${question.questionCode} · ${l10n.practiceSummaryUnanswered}',
      SessionQuestionStatus.incorrect ||
      SessionQuestionStatus.correct => question.questionCode,
    };
    // An exam may keep the results for this page, so it is the first place
    // where the person sees the right answer. A question that left the bank
    // has no text to show.
    final correctAnswerText = question.question?.correctAnswer.text;
    final showsCorrectAnswer =
        status != SessionQuestionStatus.correct && correctAnswerText != null;

    return AppListRow(
      key: PracticeSummaryQuestionTile.questionKey(question.questionCode),
      leading: SessionQuestionStatusBadge.summary(status: status),
      title: Text(
        question.question?.prompt ?? l10n.answerHistoryUnknownQuestion,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14.5),
      ),
      subtitle: Text(
        showsCorrectAnswer
            ? '$code\n${l10n.practiceSummaryCorrectAnswer(correctAnswerText)}'
            : code,
      ),
      trailing: switch (_points) {
        final points? when points != 0 => _Points(points: points),
        _ => null,
      },
    );
  }

  double? get _points => scoring?.points(
    correctCount: question.isCorrect ? 1 : 0,
    incorrectCount: question.isAnswered && !question.isCorrect ? 1 : 0,
    unansweredCount: question.isAnswered ? 0 : 1,
  );
}

class _Points extends StatelessWidget {
  const _Points({required this.points});

  final double points;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;

    return Text(
      ExamPointsFormat.signed(AppLocalizations.of(context), points),
      style: theme.typography.body.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: points > 0
            ? colors.onCorrectContainer
            : colors.onIncorrectContainer,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
