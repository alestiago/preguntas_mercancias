import 'package:flutter/widgets.dart';

/// The onboarding band: each page's illustration, cross-fading while the
/// pages slide.
///
/// Nothing moves on its own: the illustrations only fade with the swipe.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.illustrations,
    required this.page,
  });

  /// One per page, in order. A null page shows nothing.
  final List<Widget?> illustrations;

  /// The fractional page while swiping.
  final double page;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 72, 32, 8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final (index, illustration) in illustrations.indexed)
            if (illustration != null)
              Opacity(
                opacity: (1 - (page - index).abs()).clamp(0.0, 1.0),
                child: illustration,
              ),
        ],
      ),
    );
  }
}
