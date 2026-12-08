import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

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

const appVersion = '1.0.0+1';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, this.showDeveloperOptions = kDebugMode});

  /// Shows tools for developers, such as replaying onboarding. Defaults to
  /// debug builds only; tests pass it explicitly.
  final bool showDeveloperOptions;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProgressResetCubit(
        questionProgressStore: context.read<QuestionProgressStore>(),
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
    final localizations = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;
    final questionCredits = context
        .read<QuizAppConfiguration>()
        .questionCredits;
    final glossary = context.read<WatchedValue<Glossary>>().value;

    return BlocConsumer<ProgressResetCubit, ActionStatus>(
      listener: (context, status) {
        final message = switch (status) {
          ActionStatus.success => localizations.progressReset,
          ActionStatus.failure => localizations.progressResetFailure,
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
          appBar: AppTopBar(title: Text(localizations.settingsTitle)),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _SettingsSection(
                  key: const ValueKey('study-section'),
                  title: Text(localizations.studySectionTitle),
                  children: [
                    BlocBuilder<SettingsBloc, SettingsState>(
                      builder: (context, state) {
                        final onChanged = state is SettingsLoaded
                            ? (bool enabled) => context
                                  .read<SettingsBloc>()
                                  .add(AnswerShuffleToggled(enabled))
                            : null;
                        return AppListRow(
                          key: const ValueKey('shuffle-answers-switch'),
                          title: Text(localizations.shuffleAnswersTitle),
                          subtitle: Text(localizations.shuffleAnswersSubtitle),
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
                      key: const ValueKey('reset-progress-tile'),
                      title: Text(
                        localizations.resetProgress,
                        style: TextStyle(color: colors.incorrect),
                      ),
                      subtitle: Text(localizations.resetProgressSubtitle),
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
                    key: const ValueKey('glossary-section'),
                    title: Text(localizations.glossarySectionTitle),
                    children: [
                      AppListRow(
                        key: const ValueKey('glossary-tile'),
                        title: Text(localizations.glossaryTermsTitle),
                        subtitle: Text(
                          localizations.glossaryTermsSubtitle(terms.length),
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
                  title: Text(localizations.simulacroSectionTitle),
                  children: [
                    AppListRow(
                      key: const ValueKey('exam-presets-tile'),
                      title: Text(localizations.examPresetsTitle),
                      subtitle: Text(localizations.examPresetsSubtitle),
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
                    title: Text(localizations.developerOptionsTitle),
                    children: [
                      AppListRow(
                        key: const ValueKey('replay-onboarding-tile'),
                        title: Text(localizations.replayOnboarding),
                        subtitle: Text(localizations.replayOnboardingSubtitle),
                        onTap: () => AppNavigator.push<void>(
                          context,
                          Builder(
                            builder: (onboardingContext) => OnboardingPage(
                              onFinished: () =>
                                  AppNavigator.pop(onboardingContext),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                _SettingsSection(
                  key: const ValueKey('information-section'),
                  title: Text(localizations.informationSectionTitle),
                  children: [
                    AppListRow(
                      key: const ValueKey('app-version-tile'),
                      title: Text(localizations.appVersion),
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
                        key: const ValueKey('question-credits-tile'),
                        title: Text(localizations.questionCredits),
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
    final localizations = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: Text(localizations.resetProgressConfirmationTitle),
      content: Text(localizations.resetProgressConfirmationMessage),
      cancelLabel: Text(localizations.cancel),
      confirmLabel: Text(
        localizations.resetProgress,
        key: const ValueKey('confirm-reset-progress-button'),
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
