import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

final testTheme = UiKitThemeData(
  colors: UiKitColors.fromAccent(const Color(0xFF2E6E72)),
);

extension PumpUiKit on WidgetTester {
  Future<void> pumpUiKit(Widget child, {UiKitThemeData? theme}) {
    return pumpWidget(
      UiKitApp(
        theme: theme ?? testTheme,
        home: Scaffold(body: child),
      ),
    );
  }

  /// The style a [Text] without its own style ends up with.
  TextStyle renderedStyleOf(String text) {
    return renderObject<RenderParagraph>(find.text(text)).text.style!;
  }
}
