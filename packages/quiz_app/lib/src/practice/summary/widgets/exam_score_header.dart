import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../shared/exam_points_format.dart';
import '../../../shared/format_elapsed_time.dart';
import '../practice_summary.dart';

/// The result of a simulacro in points: how many it got out of the most it
/// could, and what its correct, incorrect and unanswered questions added or
/// took away.
class ExamScoreHeader extends StatelessWidget {
  const ExamScoreHeader({
    super.key,
    required this.summary,
    required this.scoring,
  });

  final PracticeSummary summary;

  /// How the answers of [summary] became points: the copy kept with the
  /// result, so a later change to the preset doesn't change it (ADR 0008).
  final ExamScoring scoring;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final correctCount = summary.correctQuestionCount;
    final incorrectCount = summary.incorrectQuestionCount;
    final unansweredCount = summary.unansweredQuestionCount;
    final points = scoring.points(
      correctCount: correctCount,
      incorrectCount: incorrectCount,
      unansweredCount: unansweredCount,
    );
    final maxPoints = scoring.maxPoints(summary.totalQuestionCount);
    final titleStyle = theme.typography.title.copyWith(
      color: colors.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppLayout.pageHorizontalInset,
        AppSpacing.space12,
        AppLayout.pageHorizontalInset,
        AppSpacing.space28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            key: const ValueKey('exam-score-points'),
            TextSpan(
              children: [
                TextSpan(
                  text: ExamPointsFormat.total(l10n, points),
                  style: titleStyle.copyWith(fontSize: 36),
                ),
                TextSpan(
                  text:
                      ' ${l10n.examScoreMaxPoints(ExamPointsFormat.total(l10n, maxPoints))}',
                  style: titleStyle.copyWith(
                    fontSize: 20,
                    color: colors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space4),
          Text(
            l10n.examScoreDetails(
              (summary.scoreRatio * 100).round(),
              formatElapsedTime(summary.elapsedTime),
            ),
            style: theme.typography.body.copyWith(
              fontSize: 14.5,
              color: colors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.space16),
          // The counts below say it for screen readers.
          ExcludeSemantics(
            child: AppProgressBar(
              total: summary.totalQuestionCount,
              segments: [
                AppProgressSegment(value: correctCount, color: colors.correct),
                AppProgressSegment(
                  value: incorrectCount,
                  color: colors.incorrect,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space16),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.space8,
              children: [
                Expanded(
                  child: _CountStat(
                    key: const ValueKey('exam-score-correct'),
                    label: l10n.examScoreCorrectCount,
                    count: correctCount,
                    points: scoring.points(
                      correctCount: correctCount,
                      incorrectCount: 0,
                      unansweredCount: 0,
                    ),
                  ),
                ),
                Expanded(
                  child: _CountStat(
                    key: const ValueKey('exam-score-incorrect'),
                    label: l10n.examScoreIncorrectCount,
                    count: incorrectCount,
                    points: scoring.points(
                      correctCount: 0,
                      incorrectCount: incorrectCount,
                      unansweredCount: 0,
                    ),
                  ),
                ),
                Expanded(
                  child: _CountStat(
                    key: const ValueKey('exam-score-unanswered'),
                    label: l10n.examScoreUnansweredCount,
                    count: unansweredCount,
                    points: scoring.points(
                      correctCount: 0,
                      incorrectCount: 0,
                      unansweredCount: unansweredCount,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How many questions ended one way, and the points they added or took
/// away. Points that change nothing are left out.
class _CountStat extends StatelessWidget {
  const _CountStat({
    super.key,
    required this.label,
    required this.count,
    required this.points,
  });

  final String label;
  final int count;
  final double points;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;

    return AppStat(
      label: Text(label),
      value: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$count'),
          if (points != 0)
            Text(
              ExamPointsFormat.signed(AppLocalizations.of(context), points),
              style: theme.typography.label.copyWith(
                fontWeight: FontWeight.w700,
                color: points > 0
                    ? colors.onCorrectContainer
                    : colors.onIncorrectContainer,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
      style: AppStatStyle(
        backgroundColor: colors.surfaceMuted,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space12,
          vertical: AppSpacing.space8 + 2,
        ),
        valueTextStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
