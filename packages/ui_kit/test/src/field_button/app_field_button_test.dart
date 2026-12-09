import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

Widget field({
  VoidCallback? onTap,
  Widget value = const Text('+1'),
  AppFieldButtonStyle? style,
}) => Center(
  child: SizedBox(
    width: 120,
    child: AppFieldButton(
      label: const Text('Acierto'),
      value: value,
      onTap: onTap ?? () {},
      style: style,
    ),
  ),
);

void main() {
  testWidgets('styles its label and value', (tester) async {
    await tester.pumpUiKit(field());

    final label = tester.renderedStyleOf('Acierto');
    expect(label.color, testTheme.colors.onSurfaceMuted);
    expect(label.fontWeight, FontWeight.w500);
    final value = tester.renderedStyleOf('+1');
    expect(value.color, testTheme.colors.onSurface);
    expect(value.fontWeight, FontWeight.w600);
  });

  testWidgets("keeps the color of the value's own style", (tester) async {
    await tester.pumpUiKit(
      field(
        value: Text(
          '−0,25',
          style: TextStyle(color: testTheme.colors.onIncorrectContainer),
        ),
      ),
    );

    final value = tester.renderedStyleOf('−0,25');
    expect(value.color, testTheme.colors.onIncorrectContainer);
    expect(value.fontWeight, FontWeight.w600);
  });

  testWidgets('is tapped on its field and on its label', (tester) async {
    var taps = 0;
    await tester.pumpUiKit(field(onTap: () => taps++));

    await tester.tap(find.text('+1'));
    await tester.tap(find.text('Acierto'));

    expect(taps, 2);
  });

  testWidgets('reads its label and value as one button', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(field());

    expect(
      tester.getSemantics(find.byType(AppFieldButton)),
      matchesSemantics(
        label: 'Acierto\n+1',
        isButton: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      field(
        style: const AppFieldButtonStyle(
          valueTextStyle: TextStyle(color: Colors.purple),
          height: 60,
        ),
      ),
    );

    final value = tester.renderedStyleOf('+1');
    expect(value.color, Colors.purple);
    expect(value.fontWeight, FontWeight.w600);
    expect(tester.getSize(find.byType(InkWell)).height, 60);
  });
}
