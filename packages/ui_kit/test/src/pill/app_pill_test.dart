import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('styles its text', (tester) async {
    await tester.pumpUiKit(const Center(child: AppPill(child: Text('3/4'))));

    final style = tester.renderedStyleOf('3/4');
    expect(style.color, testTheme.colorScheme.onPrimaryContainer);
    expect(style.fontWeight, AppTypography.strongWeight);
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      const Center(
        child: AppPill(
          style: AppPillStyle(textStyle: TextStyle(color: Colors.purple)),
          child: Text('3/4'),
        ),
      ),
    );

    final style = tester.renderedStyleOf('3/4');
    expect(style.color, Colors.purple);
    expect(style.fontWeight, AppTypography.strongWeight);
  });
}
