import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  const typography = UiKitTypography.standard();

  test('every style uses the bundled Inter', () {
    for (final style in [
      typography.display,
      typography.title,
      typography.heading,
      typography.bodyLarge,
      typography.body,
      typography.label,
      typography.code,
    ]) {
      expect(style.fontFamily, 'packages/ui_kit/Inter');
    }
  });

  test('uses only the bundled weights', () {
    for (final style in [
      typography.display,
      typography.title,
      typography.heading,
      typography.bodyLarge,
      typography.body,
      typography.label,
      typography.code,
    ]) {
      expect(
        style.fontWeight,
        isIn([FontWeight.w400, FontWeight.w500, FontWeight.w600]),
      );
    }
  });

  test('sizes go from display down to code', () {
    expect(
      typography.display.fontSize,
      greaterThan(typography.title.fontSize!),
    );
    expect(
      typography.title.fontSize,
      greaterThan(typography.heading.fontSize!),
    );
    expect(typography.heading.fontSize, greaterThan(typography.body.fontSize!));
    expect(typography.body.fontSize, greaterThan(typography.label.fontSize!));
  });

  test('copyWith replaces only the given styles', () {
    final copy = typography.copyWith(body: const TextStyle(fontSize: 99));

    expect(copy.body.fontSize, 99);
    expect(copy.title, typography.title);
  });

  test('a theme uses the standard typography by default', () {
    final theme = UiKitThemeData(
      colors: UiKitColors.fromAccent(const Color(0xFF2E6E72)),
    );

    expect(theme.typography.body, typography.body);
  });
}
