import 'package:flutter/widgets.dart';

import '../../gen/assets.gen.dart';

/// How the app shows its hand-drawn illustrations (`Assets.illustrations`).
abstract final class ScsIllustrations {
  /// One per onboarding step, in order.
  static final onboarding = [
    Assets.illustrations.stethoscope,
    Assets.illustrations.mug,
    Assets.illustrations.pen,
    Assets.illustrations.clipboardTilted,
  ];

  /// [asset] scaled to fit, as decoration: screen readers skip it.
  static Widget image(AssetGenImage asset) {
    return asset.image(fit: BoxFit.contain, excludeFromSemantics: true);
  }
}

/// The onboarding band: each step's illustration, cross-fading while the
/// pages slide.
class ScsOnboardingIllustration extends StatelessWidget {
  const ScsOnboardingIllustration({
    super.key,
    required this.page,
    required this.pageCount,
  });

  /// The fractional page while swiping.
  final double page;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    final assets = ScsIllustrations.onboarding;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 72, 32, 8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (var index = 0; index < assets.length; index++)
            Opacity(
              opacity: (1 - (page - index).abs()).clamp(0.0, 1.0),
              child: ScsIllustrations.image(assets[index]),
            ),
        ],
      ),
    );
  }
}
