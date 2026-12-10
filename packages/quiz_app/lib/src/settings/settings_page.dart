import '../glossary/cubit/glossary_terms_cubit.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:study_progress_repository/study_progress_repository.dart';

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../exam_presets/exam_presets_page.dart';
import '../glossary/glossary_page.dart';
import '../navigation/app_navigator.dart';
import '../onboarding/onboarding_page.dart';
import '../shared/state/action_cubit.dart';
import 'bloc/settings_bloc.dart';
import 'cubit/progress_reset_cubit.dart';
import 'question_credits_page.dart';
import '../navigation/app_page.dart';

const appVersion = '1.0.0+1';

class SettingsPage extends StatelessWidget implements AppPage {
  /// Finds the answer-shuffle switch in tests.
  @visibleForTesting
  static const shuffleAnswersSwitchKey = ValueKey('shuffle-answers-switch');

  /// Finds the tile that resets the progress in tests.
  static const resetProgressTileKey = ValueKey('reset-progress-tile');

  /// Finds the glossary section in tests.
  @visibleForTesting
  static const glossarySectionKey = ValueKey('glossary-section');

  /// Finds the tile that opens the glossary in tests.
  static const glossaryTileKey = ValueKey('glossary-tile');

  /// Finds the tile that opens the simulacro presets in tests.
  static const examPresetsTileKey = ValueKey('exam-presets-tile');

  /// Finds the tile that shows the onboarding again in tests.
  static const replayOnboardingTileKey = ValueKey('replay-onboarding-tile');

  /// Finds the tile that opens the question credits in tests.
  static const questionCreditsTileKey = ValueKey('question-credits-tile');

  /// Finds the button that confirms resetting the progress in tests.
  static const confirmResetProgressButtonKey = ValueKey(
    'confirm-reset-progress-button',
  );

  const SettingsPage({super.key, this.showDeveloperOptions = kDebugMode});

  /// Shows tools for developers, such as replaying onboarding. Defaults to
  /// debug builds only; tests pass it explicitly.
  final bool showDeveloperOptions;

  @override
  AnalyticsScreen get screen => AnalyticsScreen.settings;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProgressResetCubit(
        studyProgressRepository: context.read<StudyProgressRepository>(),
        examRepository: context.read<ExamRepository>(),
      ),
      child: _SettingsView(showDeveloperOptions: showDeveloperOptions),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView({required this.showDeveloperOptions});

  final bool showDeveloperOptions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;
    final questionCredits = context
        .read<QuizAppConfiguration>()
        .questionCredits
        ?.call(context);
    final glossary = context.read<GlossaryTermsCubit>().state;

    return BlocConsumer<ProgressResetCubit, ActionStatus>(
      listener: (context, status) {
        final message = switch (status) {
          ActionStatus.success => l10n.progressReset,
          ActionStatus.failure => l10n.progressResetFailure,
          ActionStatus.idle || ActionStatus.inProgress => null,
        };
        if (message != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        }
      },
      builder: (context, resetState) {
        final resetInProgress = resetState == ActionStatus.inProgress;

        return Scaffold(
          appBar: AppTopBar(title: Text(l10n.settingsTitle)),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _SettingsSection(
                  key: const ValueKey('study-section'),
                  title: Text(l10n.studySectionTitle),
                  children: [
                    BlocBuilder<SettingsBloc, SettingsState>(
                      builder: (context, state) {
                        final onChanged = state is SettingsLoaded
                            ? (bool enabled) => context
                                  .read<SettingsBloc>()
                                  .add(AnswerShuffleToggled(enabled))
                            : null;
                        return AppListRow(
                          key: SettingsPage.shuffleAnswersSwitchKey,
                          title: Text(l10n.shuffleAnswersTitle),
                          subtitle: Text(l10n.shuffleAnswersSubtitle),
                          trailing: AppSwitch(
                            value: state.answerShuffleEnabled,
                            onChanged: onChanged,
                          ),
                          onTap: onChanged == null
                              ? null
                              : () => onChanged(!state.answerShuffleEnabled),
                          showsChevron: false,
                        );
                      },
                    ),
                    AppListRow(
                      key: SettingsPage.resetProgressTileKey,
                      title: Text(
                        l10n.resetProgress,
                        style: TextStyle(color: colors.incorrect),
                      ),
                      subtitle: Text(l10n.resetProgressSubtitle),
                      trailing: resetInProgress
                          ? const SizedBox.square(
                              dimension: 24,
                              child: AppLoadingIndicator(
                                style: AppLoadingIndicatorStyle(
                                  dimension: 20,
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : null,
                      onTap: resetInProgress
                          ? null
                          : () => _confirmResetProgress(context),
                      showsChevron: false,
                    ),
                  ],
                ),
                // Only banks with a glossary (ADR 0010), loaded with the
                // catalog before settings can open.
                if (glossary.terms case final terms when terms.isNotEmpty)
                  _SettingsSection(
                    key: SettingsPage.glossarySectionKey,
                    title: Text(l10n.glossarySectionTitle),
                    children: [
                      AppListRow(
                        key: SettingsPage.glossaryTileKey,
                        title: Text(l10n.glossaryTermsTitle),
                        subtitle: Text(
                          l10n.glossaryTermsSubtitle(terms.length),
                        ),
                        onTap: () => AppNavigator.push<void>(
                          context,
                          const GlossaryPage(),
                        ),
                      ),
                    ],
                  ),
                _SettingsSection(
                  key: const ValueKey('simulacro-section'),
                  title: Text(l10n.simulacroSectionTitle),
                  children: [
                    AppListRow(
                      key: SettingsPage.examPresetsTileKey,
                      title: Text(l10n.examPresetsTitle),
                      subtitle: Text(l10n.examPresetsSubtitle),
                      onTap: () => AppNavigator.push<void>(
                        context,
                        const ExamPresetsPage(),
                      ),
                    ),
                  ],
                ),
                if (showDeveloperOptions)
                  _SettingsSection(
                    key: const ValueKey('developer-options-section'),
                    title: Text(l10n.developerOptionsTitle),
                    children: [
                      AppListRow(
                        key: SettingsPage.replayOnboardingTileKey,
                        title: Text(l10n.replayOnboarding),
                        subtitle: Text(l10n.replayOnboardingSubtitle),
                        // Settings' context pops the top route: onboarding.
                        onTap: () => AppNavigator.push<void>(
                          context,
                          OnboardingPage(
                            onFinished: () => AppNavigator.pop(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                _SettingsSection(
                  key: const ValueKey('information-section'),
                  title: Text(l10n.informationSectionTitle),
                  children: [
                    AppListRow(
                      key: const ValueKey('app-version-tile'),
                      title: Text(l10n.appVersion),
                      trailing: Text(
                        appVersion,
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          color: colors.onSurfaceMuted,
                        ),
                      ),
                    ),
                    if (questionCredits case final credits?)
                      AppListRow(
                        key: SettingsPage.questionCreditsTileKey,
                        title: Text(l10n.questionCredits),
                        onTap: () => AppNavigator.push<void>(
                          context,
                          QuestionCreditsPage(credits: credits),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmResetProgress(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: Text(l10n.resetProgressConfirmationTitle),
      content: Text(l10n.resetProgressConfirmationMessage),
      cancelLabel: Text(l10n.cancel),
      confirmLabel: Text(
        l10n.resetProgress,
        key: SettingsPage.confirmResetProgressButtonKey,
      ),
    );

    if (!confirmed || !context.mounted) {
      return;
    }

    await context.read<ProgressResetCubit>().reset();
  }
}

/// A titled group of settings, with a hairline between its [children]. On
/// wide screens it keeps the width of the app's content.
class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.children,
    super.key,
  });

  final Widget title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppContentFrame(
      heightFactor: 1,
      style: const AppContentFrameStyle(
        padding: EdgeInsets.fromLTRB(
          AppLayout.pageHorizontalInset,
          AppSpacing.space24,
          AppLayout.pageHorizontalInset,
          0,
        ),
      ),
      child: AppListSection(label: title, children: children),
    );
  }
}
