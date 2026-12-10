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

  testWidgets('labels and sizes itself like a field button', (tester) async {
    await tester.pumpUiKit(
      Row(
        children: [
          const Expanded(child: AppTextField(label: Text('Nombre'))),
          Expanded(
            child: AppFieldButton(
              label: const Text('Acierto'),
              value: const Text('+1'),
              onTap: () {},
            ),
          ),
        ],
      ),
    );

    final label = tester.renderedStyleOf('Nombre');
    final fieldButtonLabel = tester.renderedStyleOf('Acierto');
    expect(label.color, fieldButtonLabel.color);
    expect(label.fontSize, fieldButtonLabel.fontSize);
    expect(label.fontWeight, fieldButtonLabel.fontWeight);
    expect(
      tester.getTopLeft(find.byType(TextField)).dy,
      tester.getTopLeft(find.byType(InkWell)).dy,
    );
    expect(
      tester.getSize(find.byType(TextField)).height,
      tester.getSize(find.byType(InkWell)).height,
    );
  });

  testWidgets('shows an error below, with an outline of its color', (
    tester,
  ) async {
    await tester.pumpUiKit(
      const AppTextField(
        label: Text('Número de preguntas'),
        error: Text('Escribe un número del 1 al 999.'),
      ),
    );

    expect(
      tester.renderedStyleOf('Escribe un número del 1 al 999.').color,
      testTheme.colors.incorrect,
    );
    expect(
      tester.getTopLeft(find.text('Escribe un número del 1 al 999.')).dy,
      greaterThan(tester.getBottomLeft(find.byType(TextField)).dy),
    );
    final decoration = tester
        .widget<TextField>(find.byType(TextField))
        .decoration!;
    expect(
      (decoration.enabledBorder! as OutlineInputBorder).borderSide.color,
      testTheme.colors.incorrect,
    );
    expect(
      (decoration.focusedBorder! as OutlineInputBorder).borderSide.color,
      testTheme.colors.incorrect,
    );
  });

  testWidgets('reads its label, text and error together', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      AppTextField(
        label: const Text('Nombre'),
        error: const Text('Falta el nombre.'),
        controller: TextEditingController(text: 'Repaso'),
      ),
    );

    final data = tester
        .getSemantics(find.byType(AppTextField))
        .getSemanticsData();
    expect(data.label, 'Nombre\nFalta el nombre.');
    expect(data.value, 'Repaso');
    expect(data.flagsCollection.isTextField, isTrue);
    semantics.dispose();
  });
}
