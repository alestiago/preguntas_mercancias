import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../internal/material_theme.dart';
import '../theme/ui_kit_theme.dart';

/// The root of an app: navigation, localization and a [UiKitTheme] that also
/// reaches dialogs and other routes.
class UiKitApp extends StatelessWidget {
  const UiKitApp({
    super.key,
    required this.theme,
    required this.home,
    this.title = '',
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
  });

  final UiKitThemeData theme;
  final Widget home;

  /// The name that the operating system shows for the app.
  final String title;
  final Iterable<LocalizationsDelegate<Object?>>? localizationsDelegates;
  final Iterable<Locale> supportedLocales;

  @override
  Widget build(BuildContext context) {
    return material.MaterialApp(
      title: title,
      debugShowCheckedModeBanner: false,
      theme: materialThemeFor(theme),
      localizationsDelegates: localizationsDelegates,
      supportedLocales: supportedLocales,
      builder: (context, child) => UiKitTheme(data: theme, child: child!),
      home: home,
    );
  }
}
