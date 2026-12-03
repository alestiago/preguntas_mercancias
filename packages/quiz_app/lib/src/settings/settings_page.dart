import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../exam_presets/exam_presets_page.dart';
import '../navigation/app_navigator.dart';
import '../onboarding/onboarding_page.dart';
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
    final colorScheme = Theme.of(context).colorScheme;
    final questionCredits = context
        .read<QuizAppConfiguration>()
        .questionCredits;

    return BlocConsumer<ProgressResetCubit, ProgressResetState>(
      listener: (context, state) {
        final message = switch (state) {
          ProgressResetSuccess() => localizations.progressReset,
          ProgressResetFailure() => localizations.progressResetFailure,
          ProgressResetIdle() || ProgressResetInProgress() => null,
        };
        if (message != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        }
      },
      builder: (context, resetState) {
        final resetInProgress = resetState is ProgressResetInProgress;

        return Scaffold(
          appBar: AppBar(title: Text(localizations.settingsTitle)),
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
                        return SwitchListTile(
                          key: const ValueKey('shuffle-answers-switch'),
                          title: Text(localizations.shuffleAnswersTitle),
                          subtitle: Text(localizations.shuffleAnswersSubtitle),
                          value: state.answerShuffleEnabled,
                          onChanged: state is SettingsLoaded
                              ? (enabled) => context.read<SettingsBloc>().add(
                                  AnswerShuffleToggled(enabled),
                                )
                              : null,
                        );
                      },
                    ),
                    ListTile(
                      key: const ValueKey('reset-progress-tile'),
                      title: Text(
                        localizations.resetProgress,
                        style: TextStyle(
                          color: colorScheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(localizations.resetProgressSubtitle),
                      trailing: resetInProgress
                          ? const SizedBox.square(
                              dimension: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : null,
                      onTap: resetInProgress
                          ? null
                          : () => _confirmResetProgress(context),
                    ),
                  ],
                ),
                _SettingsSection(
                  key: const ValueKey('simulacro-section'),
                  title: Text(localizations.simulacroSectionTitle),
                  children: [
                    ListTile(
                      key: const ValueKey('exam-presets-tile'),
                      title: Text(localizations.examPresetsTitle),
                      subtitle: Text(localizations.examPresetsSubtitle),
                      trailing: const Icon(Icons.chevron_right),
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
                      ListTile(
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
                    ListTile(
                      key: const ValueKey('app-version-tile'),
                      title: Text(localizations.appVersion),
                      subtitle: const Text(appVersion),
                    ),
                    if (questionCredits case final credits?)
                      ListTile(
                        key: const ValueKey('question-credits-tile'),
                        title: Text(localizations.questionCredits),
                        trailing: const Icon(Icons.chevron_right),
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

/// A titled group of settings on one card, styled like the app's other cards,
/// with a line between its [children]. On wide screens it keeps the width of
/// the app's content.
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
    final theme = Theme.of(context);
    final colors = UiKitTheme.of(context).colors;

    return AppContentFrame(
      heightFactor: 1,
      style: const AppContentFrameStyle(
        padding: EdgeInsets.symmetric(
          horizontal: AppLayout.pageHorizontalInset,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colors.onSurface,
                ),
                child: title,
              ),
            ),
          ),
          AppSurface(
            style: const AppSurfaceStyle(padding: EdgeInsets.zero),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppLayout.cardRadius),
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, child) in children.indexed) ...[
                      if (index > 0)
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: colors.outlineVariant,
                        ),
                      child,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
