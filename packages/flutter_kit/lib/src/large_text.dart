import 'package:flutter/widgets.dart';

/// The text scale above which [LargeText.prefersLargeText] is true.
const largeTextScale = 1.3;

/// Whether the person reads with enlarged text.
extension LargeText on BuildContext {
  /// Whether the text scale is above [largeTextScale], so a layout should
  /// make room: stack side-by-side actions or use shorter labels.
  ///
  /// It rebuilds the caller when the text scale changes.
  bool get prefersLargeText =>
      MediaQuery.textScalerOf(this).scale(1) > largeTextScale;
}
