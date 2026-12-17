import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../gen/assets.gen.dart';
import '../internal/material_theme.dart';
import '../theme/ui_kit_theme.dart';

/// The root of an app: navigation, localization and a [UiKitTheme] that also
/// reaches dialogs and other routes.
///
/// It also adds the license of the bundled Inter font to the app's licenses.
class UiKitApp extends StatelessWidget {
  const UiKitApp({
    super.key,
    required this.theme,
    required this.home,
    this.title = '',
    this.onGenerateTitle,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.navigatorObservers = const [],
  });

  final UiKitThemeData theme;
  final Widget home;

  /// The name that the operating system shows for the app.
  final String title;

  /// Builds [title] under the app's localizations, so it can be localized.
  /// When set, it replaces [title].
  final GenerateAppTitle? onGenerateTitle;
  final Iterable<LocalizationsDelegate<Object?>>? localizationsDelegates;
  final Iterable<Locale> supportedLocales;

  /// Told about every route the app's navigator opens and closes, for
  /// instance to count screens.
  final List<NavigatorObserver> navigatorObservers;

  static var _fontLicenseRegistered = false;

  /// Adds Inter's SIL Open Font License to [LicenseRegistry], once.
  static void registerFontLicense() {
    if (_fontLicenseRegistered) {
      return;
    }
    _fontLicenseRegistered = true;
    LicenseRegistry.addLicense(() async* {
      final text = await rootBundle.loadString(UiKitAssets.fonts.inter.ofl);
      yield LicenseEntryWithLineBreaks(const ['Inter'], text);
    });
  }

  @override
  Widget build(BuildContext context) {
    registerFontLicense();
    return material.MaterialApp(
      title: title,
      onGenerateTitle: onGenerateTitle,
      debugShowCheckedModeBanner: false,
      theme: materialThemeFor(theme),
      localizationsDelegates: localizationsDelegates,
      supportedLocales: supportedLocales,
      navigatorObservers: navigatorObservers,
      builder: (context, child) => UiKitTheme(data: theme, child: child!),
      home: home,
    );
  }
}
