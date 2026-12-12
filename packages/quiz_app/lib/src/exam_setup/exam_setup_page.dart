import 'dart:math';

import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:exam_preset_repository/exam_preset_repository.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:study_progress_repository/study_progress_repository.dart';

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../exam_attempts/exam_attempt_actions.dart';
import '../exam_attempts/widgets/pending_exam_attempt_card.dart';
import '../exam_presets/exam_preset_editor_page.dart';
import '../navigation/app_navigator.dart';
import '../practice/launch/practice_launch.dart';
import '../practice/launch/exam_origin.dart';
import '../practice/practice_page.dart';
import '../practice/summary/practice_summary_page.dart';
import '../premium/premium_sheet.dart';
import '../settings/bloc/settings_bloc.dart';
import '../shared/exam_settings.dart';
import '../shared/feature_availability.dart';
import '../shared/widgets/async_state_view.dart';
import 'cubit/exam_setup_cubit.dart';
import 'searched_questions.dart';
import 'exam_option.dart';
import '../navigation/app_page.dart';

/// Chooses how the next simulacro is: the official exam or one of the user's
/// presets (ADR 0008). It draws from [catalog], or from [searchedQuestions]
/// when a search started it.
class ExamSetupPage extends StatelessWidget implements AppPage {
  /// Finds the button that creates a preset in tests.
  static const newPresetButtonKey = ValueKey(
    'simulacro-setup-new-preset-button',
  );

  /// Finds the button that starts the simulacro in tests.
  static const startButtonKey = ValueKey('simulacro-setup-start-button');

  /// Finds the option [id]: an exam or preset id, or `all-matches` in tests.
  static ValueKey<String> optionKey(String id) =>
      ValueKey('simulacro-option-$id');

  const ExamSetupPage({
    super.key,
    required this.catalog,
    this.searchedQuestions,
    this.summaryReturnDestination = PracticeSummaryReturnDestination.home,
  });

  final QuestionCatalog catalog;

  /// The matches of the search that started the setup, if any.
  final SearchedQuestions? searchedQuestions;

  /// Where the summary of the simulacro goes back to.
  final PracticeSummaryReturnDestination summaryReturnDestination;

  @override
  AnalyticsScreen get screen => AnalyticsScreen.examSetup;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ExamSetupCubit(
        examPresetRepository: context.read<ExamPresetRepository>(),
        entitlementRepository: context.read<EntitlementRepository>(),
        studyProgressRepository: context.read<StudyProgressRepository>(),
        officialExam: context.read<QuizAppConfiguration>().mainExam,
        matchCount: searchedQuestions?.questions.length,
      )..watch(),
      child: _ExamSetupView(page: this),
    );
  }
}

class _ExamSetupView extends StatelessWidget {
  const _ExamSetupView({required this.page});

  final ExamSetupPage page;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppTopBar(title: Text(l10n.simulacroSetupTitle)),
      body: SafeArea(
        child: BlocBuilder<ExamSetupCubit, AsyncState<ExamChoices>>(
          builder: (context, state) => AsyncStateView(
            state: state,
            failureMessage: Text(l10n.examPresetsLoadFailure),
            onRetry: context.read<ExamSetupCubit>().watch,
            builder: (context, choices) => _ExamSetupContent(
              state: choices,
              page: page,
              onStart: (option) => _start(context, option),
            ),
          ),
        ),
      ),
    );
  }

  /// Replaces this page with the simulacro, so its summary goes back to
  /// where the setup was opened from. A simulacro in progress must be
  /// discarded first (ADR 0009).
  Future<void> _start(BuildContext context, ExamOption option) async {
    if (!await confirmReplacingExamAttempt(context) || !context.mounted) {
      return;
    }
    final searched = page.searchedQuestions;
    final exam = option.exam;
    final cubit = context.read<ExamSetupCubit>();
    // Spends a free use of a limited exam. When none is left the option is
    // already shown locked, so there is nothing more to say.
    if (!await cubit.claimStart(option) || !context.mounted) return;
    final questions = await cubit.drawQuestions(
      option,
      searched == null ? page.catalog : QuestionCatalog(searched.questions),
      random: context.read<Random>(),
    );
    if (!context.mounted) return;
    cubit.recordStarted(option);
    AppNavigator.replace<void, void>(
      context,
      PracticePage(
        launch: practiceLaunchFactory.exam(
          exam: exam,
          questions: questions,
          origin: ExamOrigin(
            presetName: option.presetName,
            searchText: searched?.text,
          ),
          shuffleAnswers: context
              .read<SettingsBloc>()
              .state
              .answerShuffleEnabled,
        ),
        summaryReturnDestination: page.summaryReturnDestination,
      ),
    );
  }
}

class _ExamSetupContent extends StatelessWidget {
  const _ExamSetupContent({
    required this.state,
    required this.page,
    required this.onStart,
  });

  final ExamChoices state;
  final ExamSetupPage page;
  final ValueChanged<ExamOption> onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = state.selectedOption;
    final searched = page.searchedQuestions;

    return AppContentFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppLayout.pageHorizontalInset,
                vertical: AppSpacing.space12,
              ),
              children: [
                PendingExamAttemptSection(
                  catalog: page.catalog,
                  replacesRoute: true,
                  summaryReturnDestination: page.summaryReturnDestination,
                  padding: const EdgeInsets.only(bottom: AppSpacing.space16),
                ),
                if (searched != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.space16),
                    child: Text(
                      l10n.simulacroSetupSearchSummary(
                        searched.questions.length,
                        searched.text.trim(),
                      ),
                      key: const ValueKey('simulacro-setup-search-summary'),
                    ),
                  ),
                for (final option in state.options) ...[
                  _ExamOptionTile(
                    option: option,
                    isSelected: option.id == state.selectedId,
                    onSelected: () =>
                        context.read<ExamSetupCubit>().select(option.id),
                    onLocked: (locked) => _unlock(context, option, locked),
                  ),
                  const SizedBox(height: AppSpacing.space8 + 2),
                ],
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppButton(
                    key: ExamSetupPage.newPresetButtonKey,
                    kind: AppButtonKind.quiet,
                    onPressed: () => _createPreset(context),
                    leading: const Icon(Icons.add),
                    child: Text(l10n.examPresetsNew),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppLayout.pageHorizontalInset,
              AppSpacing.space8,
              AppLayout.pageHorizontalInset,
              AppSpacing.space20,
            ),
            child: AppButton(
              key: ExamSetupPage.startButtonKey,
              onPressed: selected == null ? null : () => onStart(selected),
              child: Text(l10n.simulacroSetupStart),
            ),
          ),
        ],
      ),
    );
  }

  /// Offers what unlocks [option], and selects it once unlocked.
  Future<void> _unlock(
    BuildContext context,
    ExamOption option,
    FeatureLocked locked,
  ) async {
    final cubit = context.read<ExamSetupCubit>();
    final unlocked = await PremiumSheet.show(
      context,
      feature: locked.feature,
      offer: locked.offer,
    );
    if (unlocked) {
      cubit.select(option.id);
    }
  }

  /// Opens the editor, and selects the preset it creates.
  Future<void> _createPreset(BuildContext context) async {
    final cubit = context.read<ExamSetupCubit>();
    final preset = await ExamPresetEditorPage.open(context);
    if (preset != null) {
      cubit.select(preset.id);
    }
  }
}

class _ExamOptionTile extends StatelessWidget {
  const _ExamOptionTile({
    required this.option,
    required this.isSelected,
    required this.onSelected,
    required this.onLocked,
  });

  final ExamOption option;
  final bool isSelected;
  final VoidCallback onSelected;

  /// Tapped while the app's policy locks it, to offer what unlocks it.
  final ValueChanged<FeatureLocked> onLocked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final exam = option.exam;
    final title = switch (option) {
      OfficialExamOption() => l10n.officialExamName,
      PresetOption(:final preset) => preset.name,
      AllMatchesOption() => l10n.simulacroSetupAllMatches,
    };
    final settings = describeExamSettings(l10n, exam);

    final theme = UiKitTheme.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      child: Opacity(
        // A locked option stays bright: tapping it offers Premium.
        opacity: option.isAvailable ? 1 : 0.5,
        child: AppChoiceTile(
          key: ExamSetupPage.optionKey(option.id),
          state: isSelected ? AppChoiceState.selected : AppChoiceState.idle,
          onTap: switch (option.availability) {
            _ when !option.isAvailable => null,
            FeatureAvailable() => onSelected,
            final FeatureLocked locked => () => onLocked(locked),
          },
          trailing: option is OfficialExamOption
              ? Tooltip(
                  message: l10n.officialExamLocked,
                  child: Icon(
                    Icons.lock_outline,
                    size: 18,
                    color: theme.colors.onSurfaceMuted,
                  ),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: AppSpacing.space2),
              Text(
                [
                  settings,
                  if (!option.isAvailable)
                    l10n.simulacroSetupNotEnoughQuestions,
                  ?switch (option.availability) {
                    FeatureAvailable(:final remaining?, :final limit?) =>
                      l10n.officialExamFreeUsesLeft(remaining, limit),
                    FeatureAvailable() => null,
                    FeatureLocked() => l10n.officialExamFreeUsesUsed,
                  },
                ].join('\n'),
                style: theme.typography.label.copyWith(
                  fontWeight: FontWeight.w400,
                  color: theme.colors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
