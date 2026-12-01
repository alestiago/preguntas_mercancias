import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:pm_app/src/app/theme/pm_theme.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  test('builds the mercancías theme from its brand color', () {
    expect(
      PmTheme.light.colorScheme,
      AppTheme.light(seedColor: const Color(0xFF136F63)).colorScheme,
    );
  });
}
