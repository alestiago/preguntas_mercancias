import 'package:flutter/material.dart';
import 'package:pm_app/component_library.dart';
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
        MaterialThemeAddon(
          themes: [
            WidgetbookTheme(name: 'Mercancías', data: PmTheme.light),
            // Not a real brand: shows that components follow the theme.
            WidgetbookTheme(
              name: 'Other brand color',
              data: AppTheme.light(seedColor: const Color(0xFF6A1B9A)),
            ),
          ],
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
