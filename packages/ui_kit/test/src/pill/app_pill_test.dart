import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('styles its text', (tester) async {
    await tester.pumpUiKit(const Center(child: AppPill(child: Text('3/4'))));

    final style = tester.renderedStyleOf('3/4');
    expect(style.color, testTheme.colors.onAccentContainer);
    expect(style.fontWeight, FontWeight.w600);
  });

  testWidgets('styles its icon', (tester) async {
    await tester.pumpUiKit(
      const Center(
        child: AppPill(
          style: AppPillStyle(iconSize: 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [Icon(Icons.check), Text('3/4')],
          ),
        ),
      ),
    );

    final iconTheme = IconTheme.of(tester.element(find.byIcon(Icons.check)));
    expect(iconTheme.color, testTheme.colors.onAccentContainer);
    expect(iconTheme.size, 20);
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
    expect(style.fontWeight, FontWeight.w600);
  });

  testWidgets('uses accessible foreground colors for named tones', (
    tester,
  ) async {
    await tester.pumpUiKit(
      Builder(
        builder: (context) => Column(
          children: [
            AppPill(
              style: AppPillStyle.premium(context),
              child: const Text('Premium'),
            ),
            AppPill(
              style: AppPillStyle.success(context),
              child: const Text('Este'),
            ),
            AppPill(
              style: AppPillStyle.warning(context),
              child: const Text('Aviso'),
            ),
          ],
        ),
      ),
    );
    expect(
      tester.renderedStyleOf('Premium').color,
      testTheme.colors.onPremiumAccent,
    );
    expect(
      tester.renderedStyleOf('Este').color,
      testTheme.colors.onAccentContainer,
    );
    expect(tester.renderedStyleOf('Aviso').color, testTheme.colors.reviewText);
  });
}
