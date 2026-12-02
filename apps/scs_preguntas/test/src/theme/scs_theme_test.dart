import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scs_preguntas/src/theme/scs_theme.dart';

void main() {
  test('uses its own brand color', () {
    expect(ScsTheme.light.colors.seed, const Color(0xFF1F5C99));
  });
}
