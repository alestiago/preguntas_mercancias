import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import 'premium_icon.dart';

/// Marks something the app limits: the Premium medal in gold on a circle of
/// Premium's green, without words. Screen readers and a long press say
/// "Premium".
class PremiumBadge extends StatelessWidget {
  const PremiumBadge({super.key, this.size = defaultSize});

  /// The size next to a title.
  static const defaultSize = 22.0;

  /// The circle's diameter. The medal scales with it.
  final double size;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).entitlementPremium;
    final colors = UiKitTheme.of(context).colors;

    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        label: label,
        child: ExcludeSemantics(
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.premium,
            ),
            child: PremiumIcon(size: size * 0.66, color: colors.premiumAccent),
          ),
        ),
      ),
    );
  }
}
