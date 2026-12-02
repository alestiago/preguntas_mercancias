import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

/// The brand of Preguntas SCS Enfermería.
///
/// Its own blue, not the colors of the Servicio Canario de la Salud: the app
/// is not official.
abstract final class ScsTheme {
  static const _seed = Color(0xFF1F5C99);

  static final light = UiKitThemeData(colors: UiKitColors.fromSeed(_seed));
}
