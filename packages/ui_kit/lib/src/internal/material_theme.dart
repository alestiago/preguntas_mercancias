import 'package:flutter/material.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

final _themes = Expando<ThemeData>();

/// The Material theme for widgets that Material still draws.
///
/// Internal: never export it. Nothing outside this package should depend on how
/// components are drawn.
///
/// White and flat: no elevation, no surface tint, hairline outlines, and the
/// text styles of `UiKitTypography`, so the few Material widgets that screens
/// still use (chips, form fields, dialogs, sheets, the drawer, snack bars)
/// look like the components. Screens use `ui_kit` components for buttons,
/// bars, rows and switches, so those have no theme here.
ThemeData materialThemeFor(UiKitThemeData data) {
  return _themes[data] ??= _build(data);
}

ThemeData _build(UiKitThemeData data) {
  final colors = data.colors;
  final type = data.typography;
  const transparent = Color(0x00000000);

  final scheme = ColorScheme(
    brightness: Brightness.light,
    primary: colors.accent,
    onPrimary: colors.onAccent,
    primaryContainer: colors.accentContainer,
    onPrimaryContainer: colors.onAccentContainer,
    secondary: colors.accent,
    onSecondary: colors.onAccent,
    secondaryContainer: colors.surfaceMuted,
    onSecondaryContainer: colors.onSurface,
    tertiary: colors.review,
    onTertiary: colors.surface,
    tertiaryContainer: colors.reviewContainer,
    onTertiaryContainer: colors.reviewText,
    error: colors.incorrect,
    onError: colors.surface,
    errorContainer: colors.incorrectContainer,
    onErrorContainer: colors.onIncorrectContainer,
    surface: colors.surface,
    onSurface: colors.onSurface,
    onSurfaceVariant: colors.onSurfaceMuted,
    surfaceDim: colors.surfaceMuted,
    surfaceBright: colors.surface,
    surfaceContainerLowest: colors.surface,
    surfaceContainerLow: colors.surface,
    surfaceContainer: colors.surfaceMuted,
    surfaceContainerHigh: colors.surfaceMuted,
    surfaceContainerHighest: colors.track,
    outline: colors.outlineStrong,
    outlineVariant: colors.outline,
    shadow: const Color(0x1F000000),
    scrim: colors.scrim,
    inverseSurface: colors.onSurface,
    onInverseSurface: colors.surface,
    inversePrimary: colors.accentContainer,
    surfaceTint: transparent,
  );

  final textTheme = TextTheme(
    displayLarge: type.display,
    displayMedium: type.display.copyWith(fontSize: 44, letterSpacing: -0.88),
    displaySmall: type.display.copyWith(fontSize: 36, letterSpacing: -0.72),
    headlineLarge: type.title.copyWith(fontSize: 32, letterSpacing: -0.64),
    headlineMedium: type.title,
    headlineSmall: type.heading,
    titleLarge: type.heading.copyWith(fontSize: 19, letterSpacing: -0.19),
    titleMedium: type.body.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.35,
    ),
    titleSmall: type.body.copyWith(
      fontSize: 14.5,
      fontWeight: FontWeight.w600,
      height: 1.35,
    ),
    bodyLarge: type.bodyLarge,
    bodyMedium: type.body,
    bodySmall: type.label.copyWith(fontWeight: FontWeight.w400, height: 1.35),
    labelLarge: type.body.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      height: 1.2,
    ),
    labelMedium: type.label,
    labelSmall: type.label.copyWith(fontSize: 12),
  ).apply(bodyColor: colors.onSurface, displayColor: colors.onSurface);

  final controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppLayout.controlRadius),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: type.body.fontFamily,
    textTheme: textTheme,
    scaffoldBackgroundColor: colors.background,
    canvasColor: colors.surface,
    splashFactory: InkRipple.splashFactory,
    dividerTheme: DividerThemeData(
      color: colors.outline,
      thickness: AppLayout.hairline,
      space: AppLayout.hairline,
    ),
    iconTheme: IconThemeData(color: colors.onSurface, size: 22),
    listTileTheme: ListTileThemeData(
      titleTextStyle: type.body.copyWith(
        fontSize: 15.5,
        fontWeight: FontWeight.w500,
        color: colors.onSurface,
      ),
      subtitleTextStyle: type.label.copyWith(
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: colors.onSurfaceMuted,
      ),
      iconColor: colors.onSurfaceMuted,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space20,
      ),
      minVerticalPadding: AppSpacing.space12,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surface,
      selectedColor: colors.accentContainer,
      checkmarkColor: colors.accent,
      labelStyle: type.label.copyWith(color: colors.onSurface),
      side: BorderSide(color: colors.outline),
      shape: const StadiumBorder(),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      labelStyle: type.label.copyWith(color: colors.onSurfaceMuted),
      hintStyle: type.body.copyWith(color: colors.onSurfaceMuted),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: AppSpacing.space12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppLayout.controlRadius),
        borderSide: BorderSide(color: colors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppLayout.controlRadius),
        borderSide: BorderSide(color: colors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppLayout.controlRadius),
        borderSide: BorderSide(color: colors.accent, width: 1.5),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppLayout.dialogRadius),
      ),
      titleTextStyle: type.heading.copyWith(color: colors.onSurface),
      contentTextStyle: type.body.copyWith(
        fontSize: 14.5,
        height: 1.45,
        color: colors.onSurfaceMuted,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: transparent,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      dragHandleColor: colors.track,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppLayout.sheetRadius),
        ),
      ),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: transparent,
      elevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.onSurface,
      contentTextStyle: type.body.copyWith(color: colors.surface),
      actionTextColor: colors.accentContainer,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: controlShape,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.accent,
      linearTrackColor: colors.track,
      circularTrackColor: transparent,
    ),
  );
}
