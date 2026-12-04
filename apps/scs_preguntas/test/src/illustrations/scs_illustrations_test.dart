import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scs_preguntas/gen/assets.gen.dart';
import 'package:scs_preguntas/src/illustrations/scs_illustrations.dart';

void main() {
  test('every illustration exists', () {
    for (final asset in Assets.illustrations.values) {
      expect(File(asset.path).existsSync(), isTrue, reason: asset.path);
    }
  });

  testWidgets('onboarding shows the current step only', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: ScsOnboardingIllustration(page: 1, pageCount: 4),
      ),
    );

    final opacities = tester
        .widgetList<Opacity>(find.byType(Opacity))
        .map((widget) => widget.opacity)
        .toList();
    expect(opacities, [0, 1, 0, 0]);
  });

  testWidgets('onboarding cross-fades between steps', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: ScsOnboardingIllustration(page: 0.5, pageCount: 4),
      ),
    );

    final opacities = tester
        .widgetList<Opacity>(find.byType(Opacity))
        .map((widget) => widget.opacity)
        .toList();
    expect(opacities, [0.5, 0.5, 0, 0]);
  });
}
