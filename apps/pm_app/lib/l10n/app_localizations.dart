import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of PmLocalizations
/// returned by `PmLocalizations.of(context)`.
///
/// Applications need to include `PmLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: PmLocalizations.localizationsDelegates,
///   supportedLocales: PmLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the PmLocalizations.supportedLocales
/// property.
abstract class PmLocalizations {
  PmLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static PmLocalizations of(BuildContext context) {
    return Localizations.of<PmLocalizations>(context, PmLocalizations)!;
  }

  static const LocalizationsDelegate<PmLocalizations> delegate =
      _PmLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('es')];

  /// The name of the app, shown by the system and on home.
  ///
  /// In es, this message translates to:
  /// **'Preguntas Mercancias'**
  String get appTitle;

  /// No description provided for @onboardingQuestionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Aumenta tus opciones de aprobar'**
  String get onboardingQuestionsTitle;

  /// Markdown. The count is rounded down so it stays true across bank editions.
  ///
  /// In es, this message translates to:
  /// **'Prepara el examen de mercancías con las 4000+ preguntas oficiales del **Ministerio de Transportes**.'**
  String get onboardingQuestionsBody;

  /// No description provided for @onboardingNoAdsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin anuncios'**
  String get onboardingNoAdsTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Nada interrumpe tu estudio. Sin registro y sin conexión: tus datos se quedan en tu móvil.'**
  String get onboardingNoAdsBody;

  /// No description provided for @onboardingExamTitle.
  ///
  /// In es, this message translates to:
  /// **'Llega al examen con confianza'**
  String get onboardingExamTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Haz simulacros de {questionCount} preguntas como en el examen y mira cómo sube tu nota.'**
  String onboardingExamBody(int questionCount);

  /// No description provided for @studyTipAllCorrectOptionTitle.
  ///
  /// In es, this message translates to:
  /// **'«Todas son correctas» suele ser la buena'**
  String get studyTipAllCorrectOptionTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Cuando aparece entre las opciones, es la respuesta correcta **casi 2 de cada 3 veces**. Si dudas entre ella y otra, apuesta por ella.'**
  String get studyTipAllCorrectOptionBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correcta en el 64 % de las 401 preguntas oficiales que la tienen.'**
  String get studyTipAllCorrectOptionEvidence;

  /// No description provided for @studyTipNoneCorrectOptionTitle.
  ///
  /// In es, this message translates to:
  /// **'Desconfía de «Ninguna es correcta»'**
  String get studyTipNoneCorrectOptionTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Solo es la respuesta correcta **1 de cada 9 veces**. Antes de marcarla, asegúrate de que fallan de verdad las otras tres.'**
  String get studyTipNoneCorrectOptionBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correcta en el 11 % de las 119 preguntas oficiales que la tienen.'**
  String get studyTipNoneCorrectOptionEvidence;

  /// No description provided for @studyTipCombinedOptionTitle.
  ///
  /// In es, this message translates to:
  /// **'«A y B son correctas» acierta más de la mitad'**
  String get studyTipCombinedOptionTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Las opciones que juntan dos respuestas son la correcta **más de la mitad de las veces**. Si las dos que nombra te parecen ciertas, márcala.'**
  String get studyTipCombinedOptionBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correcta en el 55 % de las 248 preguntas oficiales que la tienen.'**
  String get studyTipCombinedOptionEvidence;

  /// No description provided for @studyTipAbsoluteWordsTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuidado con «solo» y «únicamente»'**
  String get studyTipAbsoluteWordsTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Las respuestas con **solo**, **únicamente**, **exclusivamente**, **siempre** o **nunca** rara vez son las correctas. Las normas suelen tener excepciones.'**
  String get studyTipAbsoluteWordsBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'«Solo» está en la correcta en el 6 % de 770 respuestas y «siempre» en el 14 % de 490, frente al 25 % por azar.'**
  String get studyTipAbsoluteWordsEvidence;

  /// No description provided for @studyTipLongestAnswerTitle.
  ///
  /// In es, this message translates to:
  /// **'La respuesta más larga acierta algo más'**
  String get studyTipLongestAnswerTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Si no tienes ni idea, la opción más larga es la correcta **algo más a menudo**: 3 de cada 10 veces, frente a 1 de cada 4 por azar. Es una pista débil: úsala solo como último recurso.'**
  String get studyTipLongestAnswerBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correcta en el 30 % de 2.648 preguntas, frente al 25 % por azar.'**
  String get studyTipLongestAnswerEvidence;

  /// No description provided for @studyTipRecurringOptionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Las opciones que se repiten suelen ser trampa'**
  String get studyTipRecurringOptionsTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Algunas preguntas aparecen varias veces con opciones distintas. Si una opción ya te salió en otra versión de la misma pregunta, **probablemente sea incorrecta**. La que solo aparece una vez es la correcta mucho más a menudo.'**
  String get studyTipRecurringOptionsBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'En 109 grupos de preguntas repetidas, las opciones que se repiten son correctas el 19 % de las veces y las que no, el 42 %.'**
  String get studyTipRecurringOptionsEvidence;

  /// No description provided for @studyTipTrapFiguresTitle.
  ///
  /// In es, this message translates to:
  /// **'50 %, 24 horas y 10 %: cifras trampa'**
  String get studyTipTrapFiguresTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Estas cifras aparecen en las respuestas incorrectas mucho más de lo esperable. Si dudas y una opción dice **50 %**, **24 horas** o **10 %**, sospecha de ella.'**
  String get studyTipTrapFiguresBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'«50 %» está en 50 respuestas incorrectas y en 5 correctas; «24 horas», en 33 y 5; «10 %», en 32 y 6.'**
  String get studyTipTrapFiguresEvidence;

  /// No description provided for @studyTipTwinQuestionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Preguntas gemelas: lee el detalle'**
  String get studyTipTwinQuestionsTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Hay preguntas casi idénticas, con las mismas cuatro opciones, en las que cambia **un solo dato**: el tipo de vehículo, su antigüedad o el permiso. Si cambia el dato, cambia la respuesta.'**
  String get studyTipTwinQuestionsBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'28 parejas en el banco, como la frecuencia de la ITV según el vehículo.'**
  String get studyTipTwinQuestionsEvidence;

  /// No description provided for @studyTipKeyFiguresTitle.
  ///
  /// In es, this message translates to:
  /// **'Cifras que el examen repite'**
  String get studyTipKeyFiguresTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'- **2,5 t**: por debajo, ni tacógrafo ni licencia comunitaria.\n- **750 kg**: el límite del remolque ligero.\n- **400 €**: la factura simplificada y la multa máxima por una infracción leve.\n- **9 h**: la jornada ordinaria máxima y el descanso diario reducido.\n- **21 %**: el IVA del transporte de mercancías.'**
  String get studyTipKeyFiguresBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Las cantidades que más se repiten en las respuestas correctas de las 4.475 preguntas oficiales.'**
  String get studyTipKeyFiguresEvidence;

  /// No description provided for @studyTipKeyLawsTitle.
  ///
  /// In es, this message translates to:
  /// **'Seis normas, un cuarto del banco'**
  String get studyTipKeyLawsTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Una de cada cuatro preguntas se basa en una de estas: la **Ley 15/2009** del contrato de transporte, la **LOTT** y su reglamento, el **ROTT**, la **Ley de Sociedades de Capital**, el **Plan General de Contabilidad** y el **Código de Comercio**.'**
  String get studyTipKeyLawsBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Según la norma que cita cada una de las 4.475 preguntas oficiales.'**
  String get studyTipKeyLawsEvidence;

  /// No description provided for @studyTipBiggestSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Gestión comercial y financiera: 1 de cada 4'**
  String get studyTipBiggestSectionTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Es el bloque con más preguntas del banco, **un 25 %**. Tiene más que derecho civil y derecho fiscal juntos.'**
  String get studyTipBiggestSectionBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'1.118 de las 4.475 preguntas oficiales.'**
  String get studyTipBiggestSectionEvidence;

  /// No description provided for @studyTipMiddleValuesTitle.
  ///
  /// In es, this message translates to:
  /// **'Las cifras del medio no son más probables'**
  String get studyTipMiddleValuesTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Se dice que, cuando las cuatro opciones son cifras, la correcta suele estar en medio. En este banco **no es así**: acierta casi igual que al azar. Mejor apréndete la cifra.'**
  String get studyTipMiddleValuesBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correcta en el 57 % de 121 preguntas, frente al 50 % por azar: la diferencia no es significativa.'**
  String get studyTipMiddleValuesEvidence;

  /// No description provided for @studyTipShortestAnswerTitle.
  ///
  /// In es, this message translates to:
  /// **'La respuesta más corta no dice nada'**
  String get studyTipShortestAnswerTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'No es la correcta **ni más ni menos** que las demás. Su longitud no te ayuda a decidir.'**
  String get studyTipShortestAnswerBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correcta en el 23 % de 2.256 preguntas, frente al 25 % por azar.'**
  String get studyTipShortestAnswerEvidence;

  /// No description provided for @studyTipHedgeWordsTitle.
  ///
  /// In es, this message translates to:
  /// **'«Puede» o «salvo» no delatan la correcta'**
  String get studyTipHedgeWordsTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Se dice que las respuestas matizadas suelen ser ciertas. Aquí **aciertan como cualquier otra**.'**
  String get studyTipHedgeWordsBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correctas el 27 % de 976 respuestas, frente al 25 % por azar.'**
  String get studyTipHedgeWordsEvidence;

  /// No description provided for @studyTipSimilarOptionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Dos opciones casi iguales no esconden la buena'**
  String get studyTipSimilarOptionsTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Cuando dos opciones se diferencian en una o dos palabras, la correcta **no está entre ellas** más que por azar.'**
  String get studyTipSimilarOptionsBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Una de las dos es correcta en el 47 % de 463 preguntas, frente al 50 % por azar.'**
  String get studyTipSimilarOptionsEvidence;

  /// No description provided for @studyTipAnswerLetterTitle.
  ///
  /// In es, this message translates to:
  /// **'Ninguna letra acierta más'**
  String get studyTipAnswerLetterTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'En el examen, la **A**, la **B**, la **C** y la **D** son la respuesta correcta casi por igual. No elijas por la letra.'**
  String get studyTipAnswerLetterBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Cada letra es la correcta entre el 24 % y el 26 % de las 4.475 preguntas oficiales.'**
  String get studyTipAnswerLetterEvidence;

  /// No description provided for @studyTipPromptWordsTitle.
  ///
  /// In es, this message translates to:
  /// **'Repetir palabras del enunciado no la delata'**
  String get studyTipPromptWordsTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'La opción que repite más palabras de la pregunta **no acierta más** que las demás.'**
  String get studyTipPromptWordsBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correcta en el 24 % de 1.158 preguntas, frente al 25 % por azar.'**
  String get studyTipPromptWordsEvidence;
}

class _PmLocalizationsDelegate extends LocalizationsDelegate<PmLocalizations> {
  const _PmLocalizationsDelegate();

  @override
  Future<PmLocalizations> load(Locale locale) {
    return SynchronousFuture<PmLocalizations>(lookupPmLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_PmLocalizationsDelegate old) => false;
}

PmLocalizations lookupPmLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return PmLocalizationsEs();
  }

  throw FlutterError(
    'PmLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
