import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/gen/assets.gen.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('uses the Google SVG and delegates taps to the caller', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpUiKit(
      SizedBox(
        width: 560,
        child: AppContinueWithGoogleButton(
          onPressed: () => taps++,
          child: const Text('Continuar con Google'),
        ),
      ),
    );
    final button = tester.widget<AppButton>(find.byType(AppButton));
    expect(button.kind, AppButtonKind.secondary);
    expect(tester.getSize(find.byType(AppButton)), const Size(560, 50));
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    final loader = picture.bytesLoader as SvgAssetLoader;
    expect(loader.packageName, 'ui_kit');
    expect(loader.assetName, UiKitAssets.icons.google.path);
    expect(picture.excludeFromSemantics, isTrue);
    expect(picture.width, 18);
    expect(picture.colorFilter, isNull);
    await tester.tap(find.text('Continuar con Google'));
    expect(taps, 1);
  });

  testWidgets(
    'grows for a wrapped label without exceeding the available width',
    (tester) async {
      await tester.pumpUiKit(
        const SizedBox(
          width: 200,
          child: AppContinueWithGoogleButton(
            onPressed: null,
            child: Text('Continuar con Google'),
          ),
        ),
      );
      final size = tester.getSize(find.byType(AppButton));
      expect(size.width, 200);
      expect(size.height, greaterThan(50));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('keeps disabled styling and combines theme and local overrides', (
    tester,
  ) async {
    await tester.pumpUiKit(
      const AppContinueWithGoogleButton(
        onPressed: null,
        style: AppContinueWithGoogleButtonStyle(
          buttonStyle: AppButtonStyle(iconSize: 22),
        ),
        child: Text('Acceder'),
      ),
      theme: UiKitThemeData(
        colors: testTheme.colors,
        continueWithGoogleButtonStyle: const AppContinueWithGoogleButtonStyle(
          buttonStyle: AppButtonStyle(height: 58, iconSize: 20),
        ),
      ),
    );
    expect(tester.widget<AppButton>(find.byType(AppButton)).onPressed, isNull);
    expect(tester.getSize(find.byType(AppButton)).height, 58);
    expect(tester.widget<SvgPicture>(find.byType(SvgPicture)).width, 22);
    expect(
      tester.renderedStyleOf('Acceder').color,
      testTheme.colors.onSurfaceMuted,
    );
  });
}
