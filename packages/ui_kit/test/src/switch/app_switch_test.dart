import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('reports a change', (tester) async {
    bool? changed;
    await tester.pumpUiKit(
      Center(child: AppSwitch(value: false, onChanged: (v) => changed = v)),
    );

    await tester.tap(find.byType(AppSwitch));
    expect(changed, isTrue);
  });

  testWidgets('its track follows the accent when on', (tester) async {
    await tester.pumpUiKit(
      Center(child: AppSwitch(value: true, onChanged: (_) {})),
    );

    final control = tester.widget<Switch>(find.byType(Switch));
    expect(
      control.trackColor!.resolve({WidgetState.selected}),
      testTheme.colors.accent,
    );
    expect(control.trackColor!.resolve({}), testTheme.colors.track);
  });

  testWidgets('reads its semantic label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      Center(
        child: AppSwitch(
          value: true,
          onChanged: (_) {},
          semanticLabel: 'Mezclar respuestas',
        ),
      ),
    );

    expect(find.bySemanticsLabel('Mezclar respuestas'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      Center(
        child: AppSwitch(
          value: true,
          onChanged: (_) {},
          style: const AppSwitchStyle(activeTrackColor: Colors.purple),
        ),
      ),
    );

    final control = tester.widget<Switch>(find.byType(Switch));
    expect(control.trackColor!.resolve({WidgetState.selected}), Colors.purple);
    expect(control.thumbColor!.resolve({}), testTheme.colors.surface);
  });
}
