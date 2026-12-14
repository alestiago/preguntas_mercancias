import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import 'premium_icon.dart';

/// The Premium medal in a gold circle, with [specks] around it, drawn for
/// the [surface] it sits on.
///
/// It plays once when it appears: the medal pops in and the specks burst out
/// of it, and with [ripple] a ring spreads out of the medal. With reduced
/// motion it appears as it ends. It is decoration: screen readers skip it.
class PremiumEmblem extends StatefulWidget {
  const PremiumEmblem({
    super.key,
    required this.diameter,
    required this.size,
    this.specks = const [],
    this.ripple = false,
    this.surface = PremiumEmblemSurface.plain,
  });

  /// The medal's gold circle, without the halo around it.
  final double diameter;

  /// The area the emblem takes, centered on the medal. Specks may reach its
  /// edges.
  final Size size;

  final List<PremiumSpeck> specks;

  /// Whether a ring spreads out of the medal once, to celebrate.
  final bool ripple;

  final PremiumEmblemSurface surface;

  @override
  State<PremiumEmblem> createState() => _PremiumEmblemState();
}

class _PremiumEmblemState extends State<PremiumEmblem>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 900);

  static const _medalScale = Interval(0, 0.6, curve: Curves.easeOutBack);
  static const _medalOpacity = Interval(0, 0.3, curve: Curves.easeOut);
  static const _burst = Interval(0.2, 0.9, curve: Curves.easeOutCubic);
  static const _rippleSpread = Interval(0.45, 1, curve: Curves.easeOut);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    final surface = widget.surface;
    final medal = _Medal(diameter: widget.diameter, surface: surface);

    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final progress = _controller.value;
            final burst = _burst.transform(progress);
            final spread = _rippleSpread.transform(progress);
            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                for (final speck in widget.specks)
                  Transform.translate(
                    offset: speck.center * (0.3 + 0.7 * burst),
                    child: Opacity(
                      opacity: burst,
                      child: Transform.rotate(
                        angle: speck.rotationInDegrees * math.pi / 180,
                        child: Transform.scale(
                          scale: 0.3 + 0.7 * burst,
                          child: CustomPaint(
                            size: Size.square(speck.size),
                            painter: _SpeckPainter(
                              shape: speck.shape,
                              color: speck.tone.colorIn(colors, surface),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (widget.ripple && spread > 0 && spread < 1)
                  Opacity(
                    opacity: 0.8 * (1 - spread),
                    child: Transform.scale(
                      scale: 1 + 0.45 * spread,
                      child: Container(
                        width: widget.diameter,
                        height: widget.diameter,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: PremiumSpeckTone.soft.colorIn(
                              colors,
                              surface,
                            ),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                Opacity(
                  opacity: _medalOpacity.transform(progress),
                  child: Transform.scale(
                    scale: 0.6 + 0.4 * _medalScale.transform(progress),
                    child: medal,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The medal icon in a gold circle, inside a lighter halo.
class _Medal extends StatelessWidget {
  const _Medal({required this.diameter, required this.surface});

  final double diameter;
  final PremiumEmblemSurface surface;

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    final halo = (diameter * 0.07).roundToDouble();
    final white = colors.onPremium;

    return Container(
      padding: EdgeInsets.all(halo),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (surface) {
          PremiumEmblemSurface.plain => colors.premiumContainer.withValues(
            alpha: 0.5,
          ),
          PremiumEmblemSurface.premium => colors.premiumAccent.withValues(
            alpha: 0.14,
          ),
        },
      ),
      child: Container(
        width: diameter,
        height: diameter,
        alignment: Alignment.center,
        decoration: switch (surface) {
          PremiumEmblemSurface.plain => BoxDecoration(
            shape: BoxShape.circle,
            color: colors.premiumContainer,
            border: Border.all(
              color: colors.onPremiumContainer.withValues(alpha: 0.4),
              width: 1.5,
            ),
          ),
          // A gold coin: lighter at the top left, deeper at the bottom right.
          PremiumEmblemSurface.premium => BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(colors.premiumAccent, white, 0.45)!,
                colors.premiumAccent,
                Color.lerp(
                  colors.premiumAccent,
                  colors.onPremiumContainer,
                  0.35,
                )!,
              ],
              stops: const [0, 0.45, 1],
            ),
            border: Border.all(color: white.withValues(alpha: 0.45)),
          ),
        },
        child: PremiumIcon(
          size: diameter * 0.52,
          color: switch (surface) {
            PremiumEmblemSurface.plain => colors.onPremiumContainer,
            PremiumEmblemSurface.premium => colors.premium,
          },
        ),
      ),
    );
  }
}

/// What the emblem sits on, which sets its colors.
enum PremiumEmblemSurface {
  /// A light surface, such as the screen that celebrates buying Premium.
  plain,

  /// Premium's green, such as the Premium sheet: a gold medal with light
  /// gold specks.
  premium,
}

/// A small shape around the medal: a sparkle, a piece of confetti or a dot.
@immutable
class PremiumSpeck {
  const PremiumSpeck(
    this.shape, {
    required this.center,
    required this.size,
    this.rotationInDegrees = 0,
    this.tone = PremiumSpeckTone.gold,
  });

  final PremiumSpeckShape shape;

  /// Where it ends up, from the medal's center.
  final Offset center;

  /// Its longest side.
  final double size;

  /// Clockwise.
  final double rotationInDegrees;

  final PremiumSpeckTone tone;
}

enum PremiumSpeckShape {
  /// A four-pointed star.
  sparkle,

  /// A small rounded strip, twice as long as it is wide.
  confetti,
  dot,
}

/// The color of a speck, from the theme.
enum PremiumSpeckTone {
  /// The medal's gold.
  gold,

  /// Halfway between the gold and its light container.
  soft,

  /// The app's own color, so the celebration is also the brand's.
  accent;

  Color colorIn(UiKitColors colors, PremiumEmblemSurface surface) =>
      switch ((this, surface)) {
        (PremiumSpeckTone.gold, PremiumEmblemSurface.plain) =>
          colors.onPremiumContainer,
        (PremiumSpeckTone.gold, PremiumEmblemSurface.premium) =>
          colors.premiumAccent,
        (PremiumSpeckTone.soft, PremiumEmblemSurface.plain) => Color.lerp(
          colors.premiumContainer,
          colors.onPremiumContainer,
          0.5,
        )!,
        (PremiumSpeckTone.soft, PremiumEmblemSurface.premium) =>
          colors.premiumAccent.withValues(alpha: 0.6),
        (PremiumSpeckTone.accent, _) => colors.accent,
      };
}

class _SpeckPainter extends CustomPainter {
  const _SpeckPainter({required this.shape, required this.color});

  final PremiumSpeckShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final side = size.shortestSide;
    final center = size.center(Offset.zero);
    switch (shape) {
      case PremiumSpeckShape.sparkle:
        // Points at the edges, pinched in at 30% of the way to the center.
        final pinch = side * 0.15;
        final half = side / 2;
        canvas.drawPath(
          Path()
            ..moveTo(center.dx, center.dy - half)
            ..lineTo(center.dx + pinch, center.dy - pinch)
            ..lineTo(center.dx + half, center.dy)
            ..lineTo(center.dx + pinch, center.dy + pinch)
            ..lineTo(center.dx, center.dy + half)
            ..lineTo(center.dx - pinch, center.dy + pinch)
            ..lineTo(center.dx - half, center.dy)
            ..lineTo(center.dx - pinch, center.dy - pinch)
            ..close(),
          paint,
        );
      case PremiumSpeckShape.confetti:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: center, width: side * 0.55, height: side),
            const Radius.circular(2),
          ),
          paint,
        );
      case PremiumSpeckShape.dot:
        canvas.drawCircle(center, side / 2, paint);
    }
  }

  @override
  bool shouldRepaint(_SpeckPainter oldDelegate) =>
      shape != oldDelegate.shape || color != oldDelegate.color;
}
