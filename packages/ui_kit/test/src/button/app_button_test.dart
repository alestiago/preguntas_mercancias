import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('a primary button fills with the accent', (tester) async {
    await tester.pumpUiKit(
      Center(
        child: AppButton(onPressed: () {}, child: const Text('Seguir')),
      ),
    );

    expect(tester.renderedStyleOf('Seguir').color, testTheme.colors.onAccent);
    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(AppButton),
        matching: find.byType(Material),
      ),
    );
    expect(material.color, testTheme.colors.accent);
    expect(
      tester.getSize(find.byType(AppButton)).height,
      AppLayout.controlHeight,
    );
  });

  testWidgets('a secondary button has an outline', (tester) async {
    await tester.pumpUiKit(
      Center(
        child: AppButton(
          kind: AppButtonKind.secondary,
          onPressed: () {},
          child: const Text('Anterior'),
        ),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(AppButton),
        matching: find.byType(Material),
      ),
    );
    final shape = material.shape! as RoundedRectangleBorder;
    expect(shape.side.color, testTheme.colors.outline);
    expect(
      tester.renderedStyleOf('Anterior').color,
      testTheme.colors.onSurface,
    );
  });

  testWidgets('quiet and danger buttons are text only', (tester) async {
    await tester.pumpUiKit(
      Column(
        children: [
          AppButton(
            kind: AppButtonKind.quiet,
            onPressed: () {},
            child: const Text('Cancelar'),
          ),
          AppButton(
            kind: AppButtonKind.danger,
            onPressed: () {},
            child: const Text('Descartar'),
          ),
        ],
      ),
    );

    expect(tester.renderedStyleOf('Cancelar').color, testTheme.colors.accent);
    final quiet = tester.widget<Material>(
      find.descendant(
        of: find.widgetWithText(AppButton, 'Cancelar'),
        matching: find.byType(Material),
      ),
    );
    expect(quiet.color, const Color(0x00000000));
    expect(
      tester.renderedStyleOf('Descartar').color,
      testTheme.colors.incorrect,
    );
  });

  testWidgets('styles its icons and calls back', (tester) async {
    var pressed = 0;
    await tester.pumpUiKit(
      Center(
        child: AppButton(
          onPressed: () => pressed += 1,
          leading: const Icon(Icons.add),
          trailing: const Icon(Icons.arrow_forward),
          child: const Text('Nueva'),
        ),
      ),
    );

    final iconTheme = IconTheme.of(tester.element(find.byIcon(Icons.add)));
    expect(iconTheme.color, testTheme.colors.onAccent);
    expect(iconTheme.size, 18);
    await tester.tap(find.text('Nueva'));
    expect(pressed, 1);
  });

  testWidgets('without a callback it is disabled', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      const Center(child: AppButton(onPressed: null, child: Text('Guardar'))),
    );

    expect(
      tester.renderedStyleOf('Guardar').color,
      testTheme.colors.onSurfaceMuted,
    );
    expect(
      tester.getSemantics(find.byType(AppButton)),
      matchesSemantics(isButton: true, hasEnabledState: true, label: 'Guardar'),
    );
    semantics.dispose();
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      Center(
        child: AppButton(
          onPressed: () {},
          style: const AppButtonStyle(foregroundColor: Colors.purple),
          child: const Text('Seguir'),
        ),
      ),
    );

    final style = tester.renderedStyleOf('Seguir');
    expect(style.color, Colors.purple);
    expect(style.fontWeight, FontWeight.w600);
  });

  testWidgets('grows with large text instead of clipping', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpUiKit(
      SizedBox(
        width: 200,
        child: AppButton(
          onPressed: () {},
          child: const Text('Continuar practicando'),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(AppButton)).height,
      greaterThan(AppLayout.controlHeight),
    );
  });

  testWidgets('compact destructive keeps the secondary outline', (
    tester,
  ) async {
    await tester.pumpUiKit(
      Center(
        child: Builder(
          builder: (context) => AppButton(
            kind: AppButtonKind.secondary,
            style: AppButtonStyle.compact(context)
                .merge(AppButtonStyle.destructive(context)),
            onPressed: () {},
            child: const Text('Cerrar sesión'),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(AppButton)).height, 44);
    expect(tester.renderedStyleOf('Cerrar sesión').fontSize, 14.5);
    expect(
      tester.renderedStyleOf('Cerrar sesión').color,
      testTheme.colors.incorrect,
    );
    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(AppButton),
        matching: find.byType(Material),
      ),
    );
    expect(
      (material.shape! as RoundedRectangleBorder).side.color,
      testTheme.colors.outline,
    );
  });
}
