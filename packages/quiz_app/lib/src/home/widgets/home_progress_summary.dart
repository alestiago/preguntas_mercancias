import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/quiz_app_illustrations.dart';
import '../../search/widgets/question_search_field.dart';
import '../bloc/home_bloc.dart';

/// Home's progress: the number of correct questions, a bar with what is
/// correct, to review and pending, and the ways to practice, led by a bar
/// that opens the question search.
///
/// On wide screens the progress and the ways to practice sit side by side.
class HomeProgressSummary extends StatelessWidget {
  /// Finds the bar that opens the question search in tests.
  static const searchButtonKey = ValueKey('question-search-button');

  /// Finds the count of mastered questions in tests.
  @visibleForTesting
  static const correctStatKey = ValueKey('home-correct-stat');

  /// Finds the progress bar in tests.
  @visibleForTesting
  static const progressBarKey = ValueKey('home-progress-bar');

  /// Finds the action that reviews the mistakes in tests.
  static const incorrectStatKey = ValueKey('home-incorrect-stat');

  /// Finds the action that practices the pending questions in tests.
  static const unansweredStatKey = ValueKey('home-unanswered-stat');

  /// Finds the count of pending questions in tests.
  @visibleForTesting
  static const unansweredCountKey = ValueKey('home-unanswered-count');

  /// Finds the action that opens the simulacro setup in tests.
  static const startSimulacroButtonKey = ValueKey('start-simulacro-button');

  /// Finds the question count of a simulacro in tests.
  @visibleForTesting
  static const simulacroCountKey = ValueKey('home-simulacro-count');

  const HomeProgressSummary({
    super.key,
    required this.state,
    required this.examQuestionCount,
    required this.onStartSimulacroPractice,
    required this.onStartReviewPractice,
    required this.onStartPendingPractice,
    required this.onOpenSearch,
  });

  final HomeData state;
  final int examQuestionCount;
  final VoidCallback onStartSimulacroPractice;
  final VoidCallback onStartReviewPractice;
  final VoidCallback onStartPendingPractice;
  final VoidCallback onOpenSearch;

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
      onOpenSearch: onOpenSearch,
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
    final l10n = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: _CorrectCount(state: state)),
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
          key: HomeProgressSummary.progressBarKey,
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
          semanticLabel: l10n.homeProgressSemantics(
            state.correctQuestionCount,
            state.incorrectQuestionCount,
            state.unansweredQuestionCount,
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        const _Legend(),
      ],
    );
  }
}

/// The number of correct questions, large, and out of how many.
class _CorrectCount extends StatelessWidget {
  const _CorrectCount({required this.state});

  final HomeData state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final type = theme.typography;

    return MergeSemantics(
      key: HomeProgressSummary.correctStatKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.homeProgressTitle,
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
            l10n.homeCorrectOfTotal(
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
    );
  }
}

/// What each color of the progress bar means. The bar's own label says it
/// for screen readers.
class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;

    return ExcludeSemantics(
      child: Wrap(
        spacing: AppSpacing.space16,
        runSpacing: AppSpacing.space4,
        children: [
          _LegendEntry(color: colors.correct, label: l10n.correctQuestions),
          _LegendEntry(color: colors.review, label: l10n.questionsToReview),
          _LegendEntry(
            color: colors.outlineStrong,
            label: l10n.pendingQuestions,
          ),
        ],
      ),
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
    required this.onOpenSearch,
  });

  final HomeData state;
  final int examQuestionCount;
  final VoidCallback onStartSimulacroPractice;
  final VoidCallback onStartReviewPractice;
  final VoidCallback onStartPendingPractice;
  final VoidCallback onOpenSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppListSection(
          label: Text(l10n.homePracticeSectionTitle),
          style: const AppListSectionStyle(labelSpacing: AppSpacing.space8),
          children: [
            QuestionSearchBar(
              key: HomeProgressSummary.searchButtonKey,
              hint: l10n.questionSearchTitle,
              onPressed: onOpenSearch,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space4),
        _practiceRows(colors, l10n),
      ],
    );
  }

  Widget _practiceRows(UiKitColors colors, AppLocalizations l10n) {
    return AppListSection(
      dividerIndent: 52,
      children: [
        _ActionRow(
          key: HomeProgressSummary.incorrectStatKey,
          icon: Icons.replay,
          iconColor: colors.review,
          title: l10n.questionsToReview,
          subtitle: l10n.homeReviewSubtitle,
          count: state.incorrectQuestionCount,
          onTap: state.incorrectQuestionCount > 0
              ? onStartReviewPractice
              : null,
        ),
        _ActionRow(
          key: HomeProgressSummary.unansweredStatKey,
          countKey: HomeProgressSummary.unansweredCountKey,
          icon: Icons.add,
          iconColor: colors.onSurface,
          title: l10n.pendingQuestions,
          subtitle: l10n.homePendingSubtitle,
          count: state.unansweredQuestionCount,
          onTap: state.unansweredQuestionCount > 0
              ? onStartPendingPractice
              : null,
        ),
        _ActionRow(
          key: HomeProgressSummary.startSimulacroButtonKey,
          countKey: HomeProgressSummary.simulacroCountKey,
          icon: Icons.timer_outlined,
          iconColor: colors.accent,
          title: l10n.startSimulacro,
          subtitle: l10n.homeSimulacroSubtitle,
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
