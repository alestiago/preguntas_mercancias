import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A screen to test on: its size in logical pixels and its text scale.
@immutable
final class TestViewport {
  const TestViewport(this.name, this.size, {this.textScale = 1});

  static const phone = TestViewport('phone', Size(400, 800));
  static const tablet = TestViewport('tablet', Size(1200, 900));

  /// A narrow phone with the largest text people commonly use.
  static const largeText = TestViewport(
    'large_text',
    Size(360, 800),
    textScale: 2,
  );

  static const all = [phone, tablet, largeText];

  /// Short and file-name safe, for test and screenshot names.
  final String name;
  final Size size;
  final double textScale;
}

extension TestViewportTester on WidgetTester {
  /// Uses [viewport] until the test ends.
  void useViewport(TestViewport viewport) {
    view
      ..physicalSize = viewport.size
      ..devicePixelRatio = 1;
    platformDispatcher.textScaleFactorTestValue = viewport.textScale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
  }
}
