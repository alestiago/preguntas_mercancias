// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class CeladorLocalizationsEs extends CeladorLocalizations {
  CeladorLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Preguntas SCS Celador';

  @override
  String get seriesName => 'Preguntas SCS';

  @override
  String get category => 'Celador/a';

  @override
  String get status => 'Aplicación en preparación';

  @override
  String get questionCredits =>
      'Preguntas del Servicio Canario de la Salud (Gobierno de Canarias). Aplicación no oficial.';
}
