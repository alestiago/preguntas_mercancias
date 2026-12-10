import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_kit/flutter_kit.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../navigation/app_navigator.dart';
import '../../practice/launch/practice_launch.dart';
import '../../practice/practice_page.dart';
import '../../practice/session/practice_question_policy.dart';
import '../../practice/session/practice_session_configuration.dart';
import '../../settings/bloc/settings_bloc.dart';
import '../../shared/widgets/async_state_view.dart';
import '../cubit/section_selection_cubit.dart';

class SectionSelectionView extends StatelessWidget {
  /// Finds the row of [section], or of every section when null in tests.
  static ValueKey<String> rowKey(String? section) =>
      ValueKey('section-selection-${section ?? 'all'}');

  /// Finds the count of the row of [section], or of every section when null in tests.
  @visibleForTesting
  static ValueKey<String> countKey(String? section) =>
      ValueKey('section-selection-${section ?? 'all'}-count');

  const SectionSelectionView({
    super.key,
    required this.catalog,
    required this.mode,
  });

  final QuestionCatalog catalog;
  final PracticeMode mode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppTopBar(
        title: Text(switch (mode) {
          PracticeMode.review => l10n.reviewPracticeTitle,
          _ => l10n.pendingQuestions,
        }),
      ),
      body: SafeArea(
        child: BlocBuilder<SectionSelectionCubit, SectionSelectionState>(
          builder: (context, state) => AsyncStateView(
            state: state,
            failureMessage: Text(l10n.homeLoadFailure),
            onRetry: () => context.read<SectionSelectionCubit>().watch(),
            builder: (context, data) => _SectionSelectionContent(
              data: data,
              mode: mode,
              onSectionChosen: (section) =>
                  _openPractice(context, data, section),
            ),
          ),
        ),
      ),
    );
  }

  /// Starts a session of [section], or of every section when it is null.
  void _openPractice(
    BuildContext context,
    SectionSelectionData data,
    String? section,
  ) {
    final shuffleAnswers = context
        .read<SettingsBloc>()
        .state
        .answerShuffleEnabled;
    final launch = switch (mode) {
      PracticeMode.review => practiceLaunchFactory.review(
        catalog: catalog,
        shuffleAnswers: shuffleAnswers,
        section: section,
      ),
      _ => practiceLaunchFactory.pending(
        catalog: catalog,
        shuffleAnswers: shuffleAnswers,
        section: section,
        options: PendingPracticeOptions(
          initialQuestionCount: data.all.unansweredCount,
          initialQuestionCountsBySection: data.all.unansweredCountsBySection,
        ),
      ),
    };
    AppNavigator.push<void>(context, PracticePage(launch: launch));
  }
}

class _SectionSelectionContent extends StatelessWidget {
  const _SectionSelectionContent({
    required this.data,
    required this.mode,
    required this.onSectionChosen,
  });

  final SectionSelectionData data;
  final PracticeMode mode;
  final ValueChanged<String?> onSectionChosen;

  /// The questions of [summary] that a session of [mode] would ask.
  int _countFor(PracticeQuestionSummary summary) => switch (mode) {
    PracticeMode.review => summary.needsReviewCount,
    _ => summary.unansweredCount,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final allCount = _countFor(data.all);

    return AppContentFrame(
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppLayout.pageHorizontalInset,
          AppSpacing.space16,
          AppLayout.pageHorizontalInset,
          AppSpacing.space28,
        ),
        children: [
          Text(
            l10n.sectionSelectionHeading,
            style: theme.typography.heading.copyWith(
              color: theme.colors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          AppListSection(
            children: [
              _ChoiceRow(
                key: SectionSelectionView.rowKey(null),
                countKey: SectionSelectionView.countKey(null),
                leading: AppStatusBadge(
                  style: AppStatusBadgeStyle(color: theme.colors.accent),
                  child: const Icon(Icons.layers_outlined),
                ),
                title: l10n.sectionSelectionAllTitle,
                subtitle: Text(l10n.sectionSelectionAllSubtitle),
                count: allCount,
                onTap: allCount > 0 ? () => onSectionChosen(null) : null,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space28),
          AppListSection(
            label: Text(l10n.sectionSelectionListTitle),
            dividerIndent: 52,
            children: [
              for (final progress in data.sections)
                _ChoiceRow(
                  key: SectionSelectionView.rowKey(progress.section.code),
                  countKey: SectionSelectionView.countKey(
                    progress.section.code,
                  ),
                  leading: AppStatusBadge(
                    style: AppStatusBadgeStyle(color: theme.colors.onSurface),
                    // Like an icon, the code grows only so far, to stay in
                    // its badge.
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.2,
                      child: Text(
                        progress.section.code,
                        style: theme.typography.code.copyWith(letterSpacing: 0),
                      ),
                    ),
                  ),
                  title: progress.section.label,
                  subtitle: _SectionProgressLine(summary: progress.summary),
                  count: _countFor(progress.summary),
                  onTap: _countFor(progress.summary) > 0
                      ? () => onSectionChosen(progress.section.code)
                      : null,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A short bar of what is correct and to review in a section, and how many
/// of its questions are correct. With large text, only the words fit.
class _SectionProgressLine extends StatelessWidget {
  const _SectionProgressLine({required this.summary});

  final PracticeQuestionSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    final text = Text(
      AppLocalizations.of(context).sectionSelectionCorrectOfTotal(
        summary.masteredCount,
        summary.totalCount,
      ),
    );
    if (context.prefersLargeText) {
      return text;
    }

    return Row(
      children: [
        SizedBox(
          width: 56,
          child: ExcludeSemantics(
            child: AppProgressBar(
              total: summary.totalCount,
              segments: [
                AppProgressSegment(
                  value: summary.masteredCount,
                  color: colors.correct,
                ),
                AppProgressSegment(
                  value: summary.needsReviewCount,
                  color: colors.review,
                ),
              ],
              style: const AppProgressBarStyle(height: 4),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.space8),
        Flexible(child: text),
      ],
    );
  }
}

/// A row to choose, dimmed when it has nothing to practice.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    super.key,
    required this.countKey,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.count,
    required this.onTap,
  });

  final Key countKey;
  final Widget leading;
  final String title;
  final Widget subtitle;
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
          leading: leading,
          title: Text(title),
          subtitle: subtitle,
          trailing: Text('$count', key: countKey),
          onTap: onTap,
          showsChevron: true,
        ),
      ),
    );
  }
}
