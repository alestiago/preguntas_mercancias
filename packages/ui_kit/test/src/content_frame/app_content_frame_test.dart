import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  const child = SizedBox(key: ValueKey('child'), width: 5000, height: 10);
  final childFinder = find.byKey(const ValueKey('child'));

  testWidgets('limits and centers its child', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpUiKit(const AppContentFrame(child: child));

    expect(tester.getSize(childFinder).width, AppLayout.maxContentWidth);
    expect(tester.getCenter(childFinder), const Offset(600, 400));
  });

  testWidgets('applies its style', (tester) async {
    await tester.pumpUiKit(
      const AppContentFrame(
        style: AppContentFrameStyle(
          maxWidth: 100,
          padding: EdgeInsets.symmetric(horizontal: 10),
        ),
        child: child,
      ),
    );

    expect(tester.getSize(childFinder).width, 80);
  });

  testWidgets('can be only as tall as its child', (tester) async {
    await tester.pumpUiKit(
      const Align(child: AppContentFrame(heightFactor: 1, child: child)),
    );

    expect(tester.getSize(find.byType(AppContentFrame)).height, 10);
  });
}
