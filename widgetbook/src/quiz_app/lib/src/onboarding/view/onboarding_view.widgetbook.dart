import 'package:flutter/material.dart';
import 'package:pm_app/component_library.dart';
import 'package:quiz_app/component_library.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../support/callback_notification.dart';
import '../../../../../support/pm_app_assets.dart';

final onboardingViewComponent = WidgetbookComponent(
  name: 'OnboardingView',
  useCases: [
    WidgetbookUseCase(
      name: 'First launch',
      builder: (_) => PmAppAssets(child: _OnboardingStory()),
    ),
  ],
);

/// Keeps the answer-shuffle choice of the last page, as SettingsBloc does in
/// the app.
class _OnboardingStory extends StatefulWidget {
  @override
  State<_OnboardingStory> createState() => _OnboardingStoryState();
}

class _OnboardingStoryState extends State<_OnboardingStory> {
  var _answerShuffleEnabled = true;

  @override
  Widget build(BuildContext context) {
    // Widgetbook has only the shared localizations: add the app's own.
    return Localizations.override(
      context: context,
      delegates: pmConfiguration.localizationsDelegates,
      child: Builder(
        builder: (context) => OnboardingView(
          content: pmConfiguration.onboarding(context),
          onFinished: () => showCallbackNotification(context, 'onFinished'),
          answerShuffleEnabled: _answerShuffleEnabled,
          onAnswerShuffleChanged: (enabled) =>
              setState(() => _answerShuffleEnabled = enabled),
        ),
      ),
    );
  }
}
