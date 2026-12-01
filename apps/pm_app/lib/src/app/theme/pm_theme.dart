import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// The mercancías brand theme.
abstract final class PmTheme {
  static const _seedColor = Color(0xFF136F63);

  static ThemeData get light => AppTheme.light(seedColor: _seedColor);
}
