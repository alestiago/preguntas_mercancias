import 'package:flutter/material.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../widgets/premium_emblem.dart';
import 'premium_benefit_text.dart';

/// The screen that celebrates buying Premium: the medal with confetti, what
/// is now unlocked, and a button to go on with what the user tried.
///
/// [feature] is what the user bought Premium for: the button continues it.
/// The caller decides what [onContinue] and [onClose] do.
class PremiumWelcomeView extends StatelessWidget {
  const PremiumWelcomeView({
    super.key,
    required this.feature,
    required this.benefits,
    required this.onContinue,
    required this.onClose,
  });

  final Feature feature;

  /// What Premium gives, [feature] first, as `PremiumState.benefits` has it.
  final List<Feature> benefits;

  final VoidCallback onContinue;
  final VoidCallback onClose;

  /// Keeps the text to a comfortable measure.
  static const _textMaxWidth = 360.0;

  /// Confetti and sparkles around the medal, in gold and the app's color.
  static const _confetti = [
    PremiumSpeck(
      PremiumSpeckShape.confetti,
      center: Offset(-76, -64),
      size: 13,
      rotationInDegrees: -28,
    ),
    PremiumSpeck(
      PremiumSpeckShape.confetti,
      center: Offset(76, -70),
      size: 12,
      rotationInDegrees: 34,
      tone: PremiumSpeckTone.accent,
    ),
    PremiumSpeck(
      PremiumSpeckShape.confetti,
      center: Offset(-98, 15),
      size: 11,
      rotationInDegrees: 108,
      tone: PremiumSpeckTone.accent,
    ),
    PremiumSpeck(
      PremiumSpeckShape.confetti,
      center: Offset(97, 25),
      size: 10,
      rotationInDegrees: 68,
      tone: PremiumSpeckTone.soft,
    ),
    PremiumSpeck(
      PremiumSpeckShape.confetti,
      center: Offset(-55, 82),
      size: 11,
      rotationInDegrees: 40,
      tone: PremiumSpeckTone.soft,
    ),
    PremiumSpeck(
      PremiumSpeckShape.confetti,
      center: Offset(54, 86),
      size: 12,
      rotationInDegrees: -36,
    ),
    PremiumSpeck(
      PremiumSpeckShape.confetti,
      center: Offset(1, -95),
      size: 10,
      rotationInDegrees: 10,
      tone: PremiumSpeckTone.soft,
    ),
    PremiumSpeck(PremiumSpeckShape.dot, center: Offset(-67, -17), size: 6),
    PremiumSpeck(
      PremiumSpeckShape.dot,
      center: Offset(69, -14),
      size: 5,
      tone: PremiumSpeckTone.accent,
    ),
    PremiumSpeck(PremiumSpeckShape.sparkle, center: Offset(84, -32), size: 14),
    PremiumSpeck(
      PremiumSpeckShape.sparkle,
      center: Offset(-84, 52),
      size: 11,
      tone: PremiumSpeckTone.soft,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;

    return Scaffold(
      appBar: AppTopBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: l10n.premiumWelcomeClose,
            onPressed: onClose,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppLayout.pageHorizontalInset,
                AppSpacing.space16,
                AppLayout.pageHorizontalInset,
                AppSpacing.space24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _textMaxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: PremiumEmblem(
                          diameter: 120,
                          size: Size(220, 200),
                          specks: _confetti,
                          ripple: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space28),
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.premiumWelcomeTitle,
                          textAlign: TextAlign.center,
                          style: theme.typography.title.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space8),
                      Text(
                        l10n.premiumWelcomeBody,
                        textAlign: TextAlign.center,
                        style: theme.typography.bodyLarge.copyWith(
                          color: colors.onSurfaceMuted,
                        ),
                      ),
                      if (benefits.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.space28),
                        AppSurface(
                          style: AppSurfaceStyle(
                            color: colors.surfaceMuted,
                            side: BorderSide.none,
                            padding: const EdgeInsets.all(AppSpacing.space16),
                          ),
                          child: AppCheckList(
                            items: [
                              for (final benefit in benefits)
                                AppCheckListItem(
                                  title: Text(
                                    premiumBenefitText(l10n, benefit),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: AppContentFrame(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppLayout.pageHorizontalInset,
                  AppSpacing.space8,
                  AppLayout.pageHorizontalInset,
                  AppSpacing.space20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppButton(
                      onPressed: onContinue,
                      child: Text(_continueLabel(l10n)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The button goes on with what the user bought Premium for.
  String _continueLabel(AppLocalizations l10n) {
    return switch (feature) {
      Feature.officialExam => l10n.premiumWelcomeContinueOfficialExam,
      Feature.simulacro => l10n.premiumWelcomeContinueSimulacro,
      Feature.customPreset => l10n.premiumWelcomeContinueCustomPreset,
      Feature.fullSearch => l10n.premiumWelcomeContinueFullSearch,
    };
  }
}
