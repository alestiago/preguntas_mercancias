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

  testWidgets('its outline fills its height on desktop too', (tester) async {
    // Material makes fields smaller on desktop, where the outline would end
    // above the bottom of the field, and a fill or ink behind it would show
    // below. The hint stays in the middle of the outline.
    await tester.pumpUiKit(
      // A theme of its own: the Material theme is made once per theme, for
      // the platform of the moment.
      theme: UiKitThemeData(colors: testTheme.colors),
      const Column(
        children: [
          AppTextField(hint: Text('Sin icono')),
          AppTextField(hint: Text('Con icono'), leading: Icon(Icons.search)),
          AppTextField.still(hint: Text('Quieto'), leading: Icon(Icons.search)),
        ],
      ),
    );

    for (final (hint, field) in [
      ('Sin icono', find.byType(TextField).first),
      ('Con icono', find.byType(TextField).last),
      ('Quieto', find.byType(InputDecorator).last),
    ]) {
      final rect = tester.getRect(field);
      expect(rect.height, 48, reason: hint);
      expect(
        tester.getCenter(find.text(hint)).dy,
        moreOrLessEquals(rect.center.dy, epsilon: 0.5),
        reason: hint,
      );
    }
  }, variant: TargetPlatformVariant.desktop());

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

  testWidgets('writes its text with the spacing and leading of its hint', (
    tester,
  ) async {
    await tester.pumpUiKit(
      AppTextField(
        hint: const Text('Palabras o código'),
        controller: TextEditingController(text: 'metodología'),
      ),
    );
    final hint = tester.renderedStyleOf('Palabras o código');
    final field = tester.widget<EditableText>(find.byType(EditableText));

    // Material's styles add a letter spacing and an even leading of their
    // own; the field sets both, so its text and hint match.
    for (final style in [hint, field.style]) {
      expect(style.letterSpacing, 0);
      expect(style.leadingDistribution, TextLeadingDistribution.even);
      expect(style.fontSize, hint.fontSize);
    }
    // An empty line would put its baseline lower than the hint's.
    expect(field.strutStyle.forceStrutHeight, isTrue);
  });

  group('still', () {
    testWidgets('draws the field without one that can be edited', (
      tester,
    ) async {
      await tester.pumpUiKit(
        const Column(
          children: [
            AppTextField(hint: Text('Buscar'), leading: Icon(Icons.search)),
            AppTextField.still(
              hint: Text('Buscar'),
              leading: Icon(Icons.search),
            ),
          ],
        ),
      );

      expect(find.byType(EditableText), findsOneWidget);
      final fields = find.byType(AppTextField);
      expect(tester.getSize(fields.last), tester.getSize(fields.first));
      final drawn = tester.widget<InputDecorator>(
        find.descendant(of: fields.last, matching: find.byType(InputDecorator)),
      );
      final editable = tester.widget<InputDecorator>(
        find.descendant(
          of: fields.first,
          matching: find.byType(InputDecorator),
        ),
      );
      expect(drawn.decoration.fillColor, editable.decoration.fillColor);
      expect(
        drawn.decoration.contentPadding,
        editable.decoration.contentPadding,
      );
    });

    testWidgets('shows its text, and the outline of focus when focused', (
      tester,
    ) async {
      await tester.pumpUiKit(
        const AppTextField.still(
          text: 'metodología',
          focused: true,
          hint: Text('Buscar'),
        ),
      );

      expect(find.text('metodología'), findsOneWidget);
      final decorator = tester.widget<InputDecorator>(
        find.byType(InputDecorator),
      );
      expect(decorator.isFocused, isTrue);
      expect(decorator.isEmpty, isFalse);
      expect(
        (decorator.decoration.focusedBorder! as OutlineInputBorder)
            .borderSide
            .color,
        testTheme.colors.accent,
      );
    });
  });
}
