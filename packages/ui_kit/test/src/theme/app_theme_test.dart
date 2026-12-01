import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  test('defines shared layout and semantic result tokens', () {
    final resultColors = testTheme.extension<AppResultColors>();

    expect(AppLayout.maxContentWidth, 860);
    expect(resultColors, isNotNull);
    expect(resultColors!.correct, const Color(0xFF2E7D32));
    expect(testTheme.colorScheme.error, const Color(0xFFC62828));
  });

  test('takes the brand color as a parameter', () {
    final other = AppTheme.light(seedColor: const Color(0xFF1565C0));

    expect(other.colorScheme.primary, isNot(testTheme.colorScheme.primary));
    expect(other.colorScheme.error, testTheme.colorScheme.error);
  });
}
