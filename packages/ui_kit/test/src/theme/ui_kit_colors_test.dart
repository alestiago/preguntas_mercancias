import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  final green = UiKitColors.fromSeed(const Color(0xFF136F63));
  final blue = UiKitColors.fromSeed(const Color(0xFF1565C0));

  test('brand roles follow the seed', () {
    expect(green.primary, isNot(blue.primary));
    expect(green.primaryContainer, isNot(blue.primaryContainer));
  });

  test('result colors do not follow the seed', () {
    expect(green.correct, const Color(0xFF2E7D32));
    expect(green.incorrect, const Color(0xFFC62828));
    expect(green.correct, blue.correct);
    expect(green.incorrect, blue.incorrect);
  });

  test('copyWith replaces only the given roles', () {
    final copy = green.copyWith(primary: const Color(0xFF000000));

    expect(copy.primary, const Color(0xFF000000));
    expect(copy.surface, green.surface);
  });
}
