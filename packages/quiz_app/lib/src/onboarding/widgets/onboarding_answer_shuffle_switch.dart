import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';

/// The control of the last onboarding page: whether to shuffle the answers.
///
/// The same switch as in Settings, so the user recognizes it there later. It
/// shows [answerShuffleEnabled] and reports a change through [onChanged]; the
/// caller saves it. A null [onChanged] makes it read-only, as while settings
/// load.
class OnboardingAnswerShuffleSwitch extends StatelessWidget {
  /// Finds the row with the answer-shuffle switch in tests.
  static const switchKey = ValueKey('onboarding-answer-shuffle-switch');

  const OnboardingAnswerShuffleSwitch({
    super.key,
    required this.answerShuffleEnabled,
    required this.onChanged,
  });

  final bool answerShuffleEnabled;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onChanged = this.onChanged;

    return AppListRow(
      key: OnboardingAnswerShuffleSwitch.switchKey,
      title: Text(l10n.onboardingAnswerShuffleSwitch),
      subtitle: Text(l10n.onboardingAnswerShuffleRecommended),
      trailing: AppSwitch(value: answerShuffleEnabled, onChanged: onChanged),
      onTap: onChanged == null ? null : () => onChanged(!answerShuffleEnabled),
      showsChevron: false,
    );
  }
}
