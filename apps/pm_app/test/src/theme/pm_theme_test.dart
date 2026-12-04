import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pm_app/src/theme/pm_theme.dart';

void main() {
  test('uses the mercancías brand color', () {
    expect(PmTheme.light.colors.accent, const Color(0xFF136F63));
  });
}
