import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../shared/exam_points_format.dart';

/// Reminds what an incorrect or unanswered question takes away, in a
/// simulacro that keeps its results for the end, where leaving a question
/// blank may be the better choice.
class ExamPenaltyNotice extends StatelessWidget {
  const ExamPenaltyNotice({super.key, required this.scoring});

  final ExamScoring scoring;

  /// Whether [scoring] takes points away for anything, so the notice has
  /// something to say.
  static bool penalizes(ExamScoring scoring) => switch (scoring) {
    PointsExamScoring(:final incorrectPoints, :final unansweredPoints) =>
      incorrectPoints < 0 || unansweredPoints < 0,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final PointsExamScoring(
      :incorrectPoints,
      :unansweredPoints,
    ) = switch (scoring) {
      final PointsExamScoring points => points,
    };
    String amount(double points) => ExamPointsFormat.total(l10n, points.abs());
    final message = switch ((incorrectPoints < 0, unansweredPoints < 0)) {
      (true, true) => l10n.examPenaltyBoth(
        amount(incorrectPoints),
        amount(unansweredPoints),
      ),
      (true, false) => l10n.examPenaltyIncorrect(amount(incorrectPoints)),
      (false, true) => l10n.examPenaltyUnanswered(amount(unansweredPoints)),
      (false, false) => null,
    };
    if (message == null) {
      return const SizedBox.shrink();
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space8,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            Icons.info_outline,
            size: 16,
            color: colors.onSurfaceMuted,
          ),
        ),
        Expanded(
          child: Text(
            message,
            style: theme.typography.body.copyWith(
              fontSize: 13.5,
              color: colors.onSurfaceMuted,
            ),
          ),
        ),
      ],
    );
  }
}
