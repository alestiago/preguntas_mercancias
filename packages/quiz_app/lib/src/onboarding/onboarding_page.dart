import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;

import '../app/quiz_app_configuration.dart';
import '../settings/bloc/settings_bloc.dart';
import 'view/onboarding_view.dart';
import '../navigation/app_page.dart';

/// Route entry for onboarding.
///
/// The first-launch gate passes an [onFinished] that persists completion.
/// A replay (debug Settings entry, O03) passes one that pops back.
///
/// The answer-shuffle choice on the last page reads and saves the same
/// preference as Settings, through [SettingsBloc].
class OnboardingPage extends StatelessWidget implements AppPage {
  const OnboardingPage({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  AnalyticsScreen get screen => AnalyticsScreen.onboarding;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      buildWhen: (previous, current) =>
          previous.answerShuffleEnabled != current.answerShuffleEnabled ||
          (previous is SettingsLoaded) != (current is SettingsLoaded),
      builder: (context, state) => OnboardingView(
        content: context.read<QuizAppConfiguration>().onboarding(context),
        onFinished: onFinished,
        answerShuffleEnabled: state.answerShuffleEnabled,
        onAnswerShuffleChanged: state is SettingsLoaded
            ? (enabled) => context.read<SettingsBloc>().add(
                AnswerShuffleToggled(enabled),
              )
            : null,
      ),
    );
  }
}
