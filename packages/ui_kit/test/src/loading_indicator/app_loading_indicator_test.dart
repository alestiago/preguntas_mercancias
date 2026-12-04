import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('has a default size', (tester) async {
    await tester.pumpUiKit(const AppLoadingIndicator());

    expect(
      tester.getSize(find.byType(CircularProgressIndicator)),
      const Size.square(32),
    );
  });

  testWidgets('applies its style', (tester) async {
    await tester.pumpUiKit(
      const AppLoadingIndicator(
        style: AppLoadingIndicatorStyle(
          dimension: 60,
          color: Colors.purple,
          strokeWidth: 2,
        ),
      ),
    );

    final indicator = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(
      tester.getSize(find.byType(CircularProgressIndicator)),
      const Size.square(60),
    );
    expect(indicator.color, Colors.purple);
    expect(indicator.strokeWidth, 2);
  });
}
