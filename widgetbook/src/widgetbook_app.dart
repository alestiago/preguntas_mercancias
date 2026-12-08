import 'package:flutter/material.dart';
import 'package:pm_app/component_library.dart';
import 'package:quiz_app/component_library.dart';
import 'package:scs_preguntas/component_library.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import 'widgetbook_directories.dart';

final _themeAddon = ThemeAddon<UiKitThemeData>(
  themes: [
    WidgetbookTheme(name: 'Mercancías', data: PmTheme.light),
    WidgetbookTheme(name: 'SCS Enfermería', data: ScsTheme.light),
    // Not a real brand: shows that components follow the theme.
    WidgetbookTheme(
      name: 'Other brand',
      data: UiKitThemeData(
        colors: UiKitColors.fromAccent(const Color(0xFF6A1B9A)),
        surfaceStyle: const AppSurfaceStyle(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
    ),
  ],
  // The app builder provides the theme above every route, so the addon only
  // offers the picker.
  themeBuilder: (context, theme, child) => child,
);

class QuizWidgetbookApp extends StatelessWidget {
  const QuizWidgetbookApp({super.key, this.initialRoute = '/'});

  /// The use case to open first, such as `/?path=ui_kit/lib/src/pill/apppill/default`.
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      initialRoute: initialRoute,
      directories: widgetbookDirectories,
      // The same root as the apps. Addons wrap only the use case, below the
      // navigator, so sheets and dialogs would otherwise miss the theme and
      // the localizations.
      appBuilder: (context, child) => UiKitApp(
        theme: _selectedTheme(context),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Material(child: child),
      ),
      addons: [
        _themeAddon,
        LocalizationAddon(
          locales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          initialLocale: const Locale('es'),
        ),
        ViewportAddon([
          Viewports.none,
          AndroidViewports.samsungGalaxyS20,
          AndroidViewports.mediumTablet,
          MacosViewports.macbookPro,
        ]),
        TextScaleAddon(min: 1, max: 2, divisions: 4),
      ],
    );
  }
}

/// The theme picked in the theme addon, read where the addon doesn't reach.
UiKitThemeData _selectedTheme(BuildContext context) {
  final state = WidgetbookState.of(context);
  final group = FieldCodec.decodeQueryGroup(
    state.queryParams[_themeAddon.groupName],
  );
  return _themeAddon.valueFromQueryGroup(group).data;
}
