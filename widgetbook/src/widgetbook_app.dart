import 'package:flutter/material.dart';
import 'package:pm_app/component_library.dart';
import 'package:quiz_app/component_library.dart';
import 'package:scs_preguntas/component_library.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import 'widgetbook_directories.dart';

class QuizWidgetbookApp extends StatelessWidget {
  const QuizWidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      directories: widgetbookDirectories,
      addons: [
        ThemeAddon<UiKitThemeData>(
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
          themeBuilder: (context, theme, child) =>
              UiKitTheme(data: theme, child: child),
        ),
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
