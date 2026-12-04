import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('styles its hint and reports changes', (tester) async {
    String? changed;
    await tester.pumpUiKit(
      AppTextField(
        hint: const Text('Palabras o código'),
        leading: const Icon(Icons.search),
        onChanged: (text) => changed = text,
      ),
    );

    expect(
      tester.renderedStyleOf('Palabras o código').color,
      testTheme.colors.onSurfaceMuted,
    );
    expect(
      IconTheme.of(tester.element(find.byIcon(Icons.search))).color,
      testTheme.colors.onSurfaceMuted,
    );
    await tester.enterText(find.byType(TextField), 'metodología');
    expect(changed, 'metodología');
  });

  testWidgets('its outline turns to the accent with focus', (tester) async {
    await tester.pumpUiKit(const AppTextField());

    final decoration = tester
        .widget<TextField>(find.byType(TextField))
        .decoration!;
    final focused = decoration.focusedBorder! as OutlineInputBorder;
    final enabled = decoration.enabledBorder! as OutlineInputBorder;
    expect(focused.borderSide.color, testTheme.colors.accent);
    expect(enabled.borderSide.color, testTheme.colors.outline);
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      const AppTextField(
        style: AppTextFieldStyle(focusedBorderColor: Colors.purple),
      ),
    );

    final decoration = tester
        .widget<TextField>(find.byType(TextField))
        .decoration!;
    expect(
      (decoration.focusedBorder! as OutlineInputBorder).borderSide.color,
      Colors.purple,
    );
    expect(
      (decoration.enabledBorder! as OutlineInputBorder).borderSide.color,
      testTheme.colors.outline,
    );
  });
}
