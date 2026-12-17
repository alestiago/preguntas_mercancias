import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/gen/assets.gen.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('uses the Email SVG and delegates taps to the caller', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpUiKit(
      SizedBox(
        width: 560,
        child: AppContinueWithEmailButton(
          onPressed: () => taps++,
          child: const Text('Continuar con correo electrónico'),
        ),
      ),
    );
    final button = tester.widget<AppButton>(find.byType(AppButton));
    expect(button.kind, AppButtonKind.quiet);
    expect(tester.getSize(find.byType(AppButton)), const Size(560, 44));
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    final loader = picture.bytesLoader as SvgAssetLoader;
    expect(loader.packageName, 'ui_kit');
    expect(loader.assetName, UiKitAssets.icons.email.path);
    expect(picture.excludeFromSemantics, isTrue);
    expect(picture.width, 16);
    expect(
      loader.theme!.currentColor,
      tester.renderedStyleOf('Continuar con correo electrónico').color,
    );
    await tester.tap(find.text('Continuar con correo electrónico'));
    expect(taps, 1);
  });

  testWidgets(
    'grows for a wrapped label without exceeding the available width',
    (tester) async {
      await tester.pumpUiKit(
        const SizedBox(
          width: 200,
          child: AppContinueWithEmailButton(
            onPressed: null,
            child: Text('Continuar con correo electrónico'),
          ),
        ),
      );
      final size = tester.getSize(find.byType(AppButton));
      expect(size.width, 200);
      expect(size.height, greaterThan(44));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('keeps disabled styling and combines theme and local overrides', (
    tester,
  ) async {
    await tester.pumpUiKit(
      const AppContinueWithEmailButton(
        onPressed: null,
        style: AppContinueWithEmailButtonStyle(
          buttonStyle: AppButtonStyle(iconSize: 22),
        ),
        child: Text('Acceder'),
      ),
      theme: UiKitThemeData(
        colors: testTheme.colors,
        continueWithEmailButtonStyle: const AppContinueWithEmailButtonStyle(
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
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(
      (picture.bytesLoader as SvgAssetLoader).theme!.currentColor,
      testTheme.colors.onSurfaceMuted,
    );
  });
}
