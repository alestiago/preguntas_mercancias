import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/quiz_app_illustrations.dart';
import '../bloc/home_bloc.dart';

/// Home's progress: the number of correct questions, a bar with what is
/// correct, to review and pending, and the ways to practice.
///
/// On wide screens the progress and the ways to practice sit side by side.
class HomeProgressSummary extends StatelessWidget {
  const HomeProgressSummary({
    super.key,
    required this.state,
    required this.examQuestionCount,
    required this.onStartSimulacroPractice,
    required this.onStartReviewPractice,
    required this.onStartPendingPractice,
  });

  final HomeData state;
  final int examQuestionCount;
  final VoidCallback onStartSimulacroPractice;
  final VoidCallback onStartReviewPractice;
  final VoidCallback onStartPendingPractice;

  /// From this width, the progress and the actions go in two columns.
  static const _twoColumnWidth = 720.0;

  @override
  Widget build(BuildContext context) {
    final progress = _Progress(state: state);
    final actions = _PracticeActions(
      state: state,
      examQuestionCount: examQuestionCount,
      onStartSimulacroPractice: onStartSimulacroPractice,
      onStartReviewPractice: onStartReviewPractice,
      onStartPendingPractice: onStartPendingPractice,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _twoColumnWidth) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: progress),
              const SizedBox(width: 56),
              Expanded(child: actions),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [progress, const SizedBox(height: 32), actions],
        );
      },
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.state});

  final HomeData state;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final type = theme.typography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: MergeSemantics(
                key: const ValueKey('home-correct-stat'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations.homeProgressTitle,
                      style: type.label.copyWith(
                        fontSize: 14,
                        color: colors.onSurfaceMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    Text(
                      '${state.correctQuestionCount}',
                      key: const ValueKey('home-correct-count'),
                      style: type.display.copyWith(color: colors.onSurface),
                    ),
                    Text(
                      localizations.homeCorrectOfTotal(
                        state.correctQuestionCount,
                        state.totalQuestionCount,
                      ),
                      style: type.body.copyWith(
                        fontSize: 14.5,
                        color: colors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (QuizAppIllustrations.of(context).home case final illustration?)
              ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 120,
                    maxHeight: 120,
                  ),
                  child: illustration,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.space20),
        AppProgressBar(
          key: const ValueKey('home-progress-bar'),
          total: state.totalQuestionCount,
          segments: [
            AppProgressSegment(
              value: state.correctQuestionCount,
              color: colors.correct,
            ),
            AppProgressSegment(
              value: state.incorrectQuestionCount,
              color: colors.review,
            ),
          ],
          semanticLabel: localizations.homeProgressSemantics(
            state.correctQuestionCount,
            state.incorrectQuestionCount,
            state.unansweredQuestionCount,
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        ExcludeSemantics(
          child: Wrap(
            spacing: AppSpacing.space16,
            runSpacing: AppSpacing.space4,
            children: [
              _LegendEntry(
                color: colors.correct,
                label: localizations.correctQuestions,
              ),
              _LegendEntry(
                color: colors.review,
                label: localizations.questionsToReview,
              ),
              _LegendEntry(
                color: colors.outlineStrong,
                label: localizations.pendingQuestions,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendEntry extends StatelessWidget {
  const _LegendEntry({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.typography.label.copyWith(
            fontWeight: FontWeight.w400,
            color: theme.colors.onSurfaceMuted,
          ),
        ),
      ],
    );
  }
}

class _PracticeActions extends StatelessWidget {
  const _PracticeActions({
    required this.state,
    required this.examQuestionCount,
    required this.onStartSimulacroPractice,
    required this.onStartReviewPractice,
    required this.onStartPendingPractice,
  });

  final HomeData state;
  final int examQuestionCount;
  final VoidCallback onStartSimulacroPractice;
  final VoidCallback onStartReviewPractice;
  final VoidCallback onStartPendingPractice;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;

    return AppListSection(
      label: Text(localizations.homePracticeSectionTitle),
      dividerIndent: 52,
      children: [
        _ActionRow(
          key: const ValueKey('home-incorrect-stat'),
          icon: Icons.replay,
          iconColor: colors.review,
          title: localizations.questionsToReview,
          subtitle: localizations.homeReviewSubtitle,
          count: state.incorrectQuestionCount,
          onTap: state.incorrectQuestionCount > 0
              ? onStartReviewPractice
              : null,
        ),
        _ActionRow(
          key: const ValueKey('home-unanswered-stat'),
          countKey: const ValueKey('home-unanswered-count'),
          icon: Icons.add,
          iconColor: colors.onSurface,
          title: localizations.pendingQuestions,
          subtitle: localizations.homePendingSubtitle,
          count: state.unansweredQuestionCount,
          onTap: state.unansweredQuestionCount > 0
              ? onStartPendingPractice
              : null,
        ),
        _ActionRow(
          key: const ValueKey('start-simulacro-button'),
          countKey: const ValueKey('home-simulacro-count'),
          icon: Icons.timer_outlined,
          iconColor: colors.accent,
          title: localizations.startSimulacro,
          subtitle: localizations.homeSimulacroSubtitle,
          count: examQuestionCount,
          onTap: onStartSimulacroPractice,
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    this.countKey,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.count,
    required this.onTap,
  });

  final Key? countKey;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: AppListRow(
          leading: AppStatusBadge(
            style: AppStatusBadgeStyle(color: iconColor),
            child: Icon(icon),
          ),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: Text('$count', key: countKey),
          onTap: onTap,
          showsChevron: true,
        ),
      ),
    );
  }
}
