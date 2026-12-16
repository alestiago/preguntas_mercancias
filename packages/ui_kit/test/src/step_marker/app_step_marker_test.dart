import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('numbers pending steps and replaces the number on completion', (
    tester,
  ) async {
    for (final state in AppStepState.values) {
      await tester.pumpUiKit(
        Center(
          child: AppStepMarker(
            state: state,
            semanticLabel: 'Paso 2',
            child: const Text('2'),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Paso 2'), findsOneWidget);
      if (state == AppStepState.done) {
        expect(find.byIcon(Icons.check), findsOneWidget);
        expect(find.text('2'), findsNothing);
      } else {
        expect(
          tester.renderedStyleOf('2').color,
          state == AppStepState.current
              ? testTheme.colors.accent
              : testTheme.colors.onSurfaceMuted,
        );
      }
    }
  });
  testWidgets('local foreground overrides the theme and keeps its size', (
    tester,
  ) async {
    await tester.pumpUiKit(
      const Center(
        child: AppStepMarker(
          state: AppStepState.current,
          style: AppStepMarkerStyle(currentColor: Colors.orange),
          child: Text('1'),
        ),
      ),
      theme: UiKitThemeData(
        colors: testTheme.colors,
        stepMarkerStyle: const AppStepMarkerStyle(
          size: 36,
          currentColor: Colors.blue,
        ),
      ),
    );
    expect(tester.getSize(find.byType(AppStepMarker)), const Size.square(36));
    expect(tester.renderedStyleOf('1').color, Colors.orange);
  });
}
