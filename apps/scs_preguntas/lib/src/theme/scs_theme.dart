import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

/// The brand of Preguntas SCS Enfermería.
///
/// Its own teal, taken from the app's illustrations, not the colors of the
/// Servicio Canario de la Salud: the app is not official.
abstract final class ScsTheme {
  static const _accent = Color(0xFF2E6E72);

  static final light = UiKitThemeData(colors: UiKitColors.fromAccent(_accent));
}
