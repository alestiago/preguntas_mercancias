import 'package:flutter/material.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../shared/feature_availability.dart';
import '../premium_sheet.dart';
import 'premium_button.dart';

/// The main button of an action an app may limit, such as starting the
/// official exam or saving a preset (ADR 0012). Its [availability] decides
/// what it looks like and does:
///
/// - **Locked**: a [PremiumButton] that opens the sheet selling what unlocks
///   it, then calls [onUnlocked] once it is unlocked.
/// - **Premium's** (counting free uses, or bought,
///   [FeatureAvailability.isPremiumAction]): a [PremiumButton] that runs
///   [onPressed] at once, so the mark stays after the purchase.
/// - **Free**: a plain [AppButton] that runs [onPressed].
/// - **Turned off** (null): a disabled [AppButton].
class FeatureActionButton extends StatelessWidget {
  const FeatureActionButton({
    super.key,
    required this.availability,
    required this.onPressed,
    required this.onUnlocked,
    required this.child,
  });

  final FeatureAvailability? availability;

  /// Runs the action. Null disables the button, such as while saving.
  final VoidCallback? onPressed;

  /// Called once the sheet opened for a locked action unlocks it.
  final VoidCallback onUnlocked;

  /// What the button does, such as "Empezar".
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final onPressed = this.onPressed;
    return switch (availability) {
      final FeatureLocked locked => PremiumButton(
        onPressed: onPressed == null ? null : () => _unlock(context, locked),
        child: child,
      ),
      FeatureAvailable(isPremiumAction: true) => PremiumButton(
        onPressed: onPressed,
        child: child,
      ),
      FeatureAvailable() => AppButton(onPressed: onPressed, child: child),
      // The app turned it off for good: nothing would unlock it.
      null => AppButton(onPressed: null, child: child),
    };
  }

  Future<void> _unlock(BuildContext context, FeatureLocked locked) async {
    // Each entitlement has its own sheet: a new one doesn't compile here
    // until it has one.
    final unlocked = switch (locked.entitlement) {
      Entitlement.premium => await PremiumSheet.show(
        context,
        feature: locked.feature,
      ),
    };
    if (unlocked && context.mounted) {
      onUnlocked();
    }
  }
}
