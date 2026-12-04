import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scs_preguntas/src/theme/scs_theme.dart';

void main() {
  test('uses the teal of its illustrations as its accent', () {
    expect(ScsTheme.light.colors.accent, const Color(0xFF2E6E72));
  });
}
