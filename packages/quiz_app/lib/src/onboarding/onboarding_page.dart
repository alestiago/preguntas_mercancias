import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app/quiz_app_configuration.dart';
import 'view/onboarding_view.dart';

/// Route entry for onboarding.
///
/// The first-launch gate passes an [onFinished] that persists completion.
/// A replay (debug Settings entry, O03) passes one that pops back.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  Widget build(BuildContext context) {
    return OnboardingView(
      content: context.read<QuizAppConfiguration>().onboarding,
      onFinished: onFinished,
    );
  }
}
