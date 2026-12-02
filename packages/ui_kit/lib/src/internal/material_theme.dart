import 'package:flutter/material.dart';

import '../theme/ui_kit_theme.dart';

final _themes = Expando<ThemeData>();

/// The Material theme for widgets that Material still draws.
///
/// Internal: never export it. Nothing outside this package should depend on how
/// components are drawn.
ThemeData materialThemeFor(UiKitThemeData data) {
  return _themes[data] ??= _build(data);
}

ThemeData _build(UiKitThemeData data) {
  final colors = data.colors;
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: colors.seed).copyWith(
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      primaryContainer: colors.primaryContainer,
      onPrimaryContainer: colors.onPrimaryContainer,
      secondaryContainer: colors.secondaryContainer,
      onSecondaryContainer: colors.onSecondaryContainer,
      surface: colors.surface,
      onSurface: colors.onSurface,
      onSurfaceVariant: colors.onSurfaceVariant,
      outline: colors.outline,
      outlineVariant: colors.outlineVariant,
      error: colors.incorrect,
      errorContainer: colors.incorrectContainer,
      onErrorContainer: colors.onIncorrectContainer,
    ),
    scaffoldBackgroundColor: colors.background,
    useMaterial3: true,
  );
}
