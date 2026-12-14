import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

/// WCAG 2 contrast ratio between two opaque colors.
double contrast(Color a, Color b) {
  final (light, dark) = a.computeLuminance() > b.computeLuminance()
      ? (a, b)
      : (b, a);
  return (light.computeLuminance() + 0.05) / (dark.computeLuminance() + 0.05);
}

void main() {
  final teal = UiKitColors.fromAccent(const Color(0xFF2E6E72));
  final blue = UiKitColors.fromAccent(const Color(0xFF1F4E79));

  test('brand roles follow the accent', () {
    expect(teal.accent, const Color(0xFF2E6E72));
    expect(teal.accentContainer, isNot(blue.accentContainer));
    expect(teal.onAccentContainer, isNot(blue.onAccentContainer));
  });

  test('neutrals and status colors do not follow the accent', () {
    expect(teal.background, const Color(0xFFFFFFFF));
    expect(teal.onSurface, blue.onSurface);
    expect(teal.incorrect, blue.incorrect);
    expect(teal.review, blue.review);
    expect(teal.premium, blue.premium);
  });

  test('a correct answer uses the accent unless told otherwise', () {
    expect(teal.correct, teal.accent);
    expect(teal.correctContainer, teal.accentContainer);

    final green = UiKitColors.fromAccent(
      const Color(0xFF1F4E79),
      correct: const Color(0xFF2E7D32),
    );
    expect(green.correct, const Color(0xFF2E7D32));
    expect(green.correctContainer, isNot(green.accentContainer));
  });

  test('copyWith replaces only the given roles', () {
    final copy = teal.copyWith(accent: const Color(0xFF000000));

    expect(copy.accent, const Color(0xFF000000));
    expect(copy.surface, teal.surface);
  });

  group('contrast', () {
    for (final (name, colors) in [('teal', teal), ('blue', blue)]) {
      test('$name: text roles meet 4.5:1', () {
        final pairs = {
          'onSurface': (colors.onSurface, colors.background),
          'onSurfaceMuted': (colors.onSurfaceMuted, colors.background),
          'onSurfaceMuted on surfaceMuted': (
            colors.onSurfaceMuted,
            colors.surfaceMuted,
          ),
          'accent': (colors.accent, colors.background),
          'onAccent': (colors.onAccent, colors.accent),
          'onAccentContainer': (
            colors.onAccentContainer,
            colors.accentContainer,
          ),
          'incorrect': (colors.incorrect, colors.background),
          'onIncorrectContainer': (
            colors.onIncorrectContainer,
            colors.incorrectContainer,
          ),
          'onCorrectContainer': (
            colors.onCorrectContainer,
            colors.correctContainer,
          ),
          'reviewText': (colors.reviewText, colors.background),
          'reviewText on reviewContainer': (
            colors.reviewText,
            colors.reviewContainer,
          ),
          'onPremium': (colors.onPremium, colors.premium),
          'onPremiumAccent': (colors.onPremiumAccent, colors.premiumAccent),
          'onPremiumContainer': (
            colors.onPremiumContainer,
            colors.premiumContainer,
          ),
        };
        for (final MapEntry(key: role, value: (foreground, background))
            in pairs.entries) {
          expect(
            contrast(foreground, background),
            greaterThanOrEqualTo(4.5),
            reason: role,
          );
        }
      });

      test('$name: the premium gold stands out on the premium green', () {
        expect(
          contrast(colors.premiumAccent, colors.premium),
          greaterThanOrEqualTo(3),
        );
      });

      test('$name: mark roles meet 3:1', () {
        for (final (role, color) in [
          ('review', colors.review),
          ('premium', colors.premium),
          ('correct', colors.correct),
          ('incorrect', colors.incorrect),
          ('outlineStrong', colors.outlineStrong),
        ]) {
          expect(
            contrast(color, colors.background),
            greaterThanOrEqualTo(3),
            reason: role,
          );
        }
      });
    }
  });
}
