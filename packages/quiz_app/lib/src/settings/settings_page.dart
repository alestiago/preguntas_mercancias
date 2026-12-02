import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../navigation/app_navigator.dart';
import '../onboarding/onboarding_page.dart';
import 'bloc/settings_bloc.dart';
import 'cubit/progress_reset_cubit.dart';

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
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(localizations.appVersion),
                  subtitle: const Text(appVersion),
                ),
                if (context.read<QuizAppConfiguration>().questionCredits
                    case final credits?) ...[
                  const Divider(height: 1),
                  ListTile(
                    key: const ValueKey('question-credits-tile'),
                    leading: const Icon(Icons.source_outlined),
                    title: Text(localizations.questionCredits),
                    subtitle: Text(credits),
                  ),
                ],
                const Divider(height: 1),
                BlocBuilder<SettingsBloc, SettingsState>(
                  builder: (context, state) {
                    return SwitchListTile(
                      key: const ValueKey('shuffle-answers-switch'),
                      secondary: const Icon(Icons.shuffle),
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
                const Divider(height: 1),
                ListTile(
                  key: const ValueKey('reset-progress-tile'),
                  leading: resetInProgress
                      ? const SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.restart_alt, color: colorScheme.error),
                  title: Text(
                    localizations.resetProgress,
                    style: TextStyle(
                      color: colorScheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: resetInProgress
                      ? null
                      : () => _confirmResetProgress(context),
                ),
                if (showDeveloperOptions) ...[
                  const Divider(height: 1),
                  ListTile(
                    key: const ValueKey('replay-onboarding-tile'),
                    leading: const Icon(Icons.slideshow_outlined),
                    title: Text(localizations.replayOnboarding),
                    subtitle: Text(localizations.replayOnboardingSubtitle),
                    onTap: () => AppNavigator.push<void>(
                      context,
                      Builder(
                        builder: (onboardingContext) => OnboardingPage(
                          onFinished: () => AppNavigator.pop(onboardingContext),
                        ),
                      ),
                    ),
                  ),
                ],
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
