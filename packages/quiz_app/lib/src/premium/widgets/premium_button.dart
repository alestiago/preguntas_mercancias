import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import 'premium_icon.dart';

/// A main button whose action is Premium's, such as starting the official
/// exam or saving a preset: in Premium's green, with the gold Premium icon
/// before [child]. Screen readers say "Premium" with it.
///
/// It looks the same whether the user has Premium or not, so a feature keeps
/// its mark after the purchase. Locked, [onPressed] offers Premium; for a
/// user who has it, [onPressed] does the action.
class PremiumButton extends StatelessWidget {
  const PremiumButton({
    super.key,
    required this.onPressed,
    required this.child,
  });

  /// Null disables it, such as while something is being saved.
  final VoidCallback? onPressed;

  /// What the button would do with Premium, such as "Empezar".
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;

    return AppButton(
      onPressed: onPressed,
      style: AppButtonStyle(
        backgroundColor: colors.premium,
        foregroundColor: colors.onPremium,
      ),
      leading: Semantics(
        label: l10n.entitlementPremium,
        child: PremiumIcon(color: colors.premiumAccent),
      ),
      child: child,
    );
  }
}
