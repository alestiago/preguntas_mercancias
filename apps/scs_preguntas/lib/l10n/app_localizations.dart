import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ScsLocalizations
/// returned by `ScsLocalizations.of(context)`.
///
/// Applications need to include `ScsLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ScsLocalizations.localizationsDelegates,
///   supportedLocales: ScsLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ScsLocalizations.supportedLocales
/// property.
abstract class ScsLocalizations {
  ScsLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ScsLocalizations of(BuildContext context) {
    return Localizations.of<ScsLocalizations>(context, ScsLocalizations)!;
  }

  static const LocalizationsDelegate<ScsLocalizations> delegate =
      _ScsLocalizationsDelegate();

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
  /// **'Preguntas SCS Enfermería'**
  String get appTitle;

  /// The SCS allows reuse if the source is cited. See the bank's README.
  ///
  /// In es, this message translates to:
  /// **'Repertorio definitivo de preguntas de Enfermería del Servicio Canario de la Salud (Gobierno de Canarias), certificado el 30/11/2023. Esta app no es oficial ni está vinculada al Servicio Canario de la Salud.'**
  String get questionCredits;

  /// No description provided for @onboardingQuestionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Aumenta tus opciones de aprobar'**
  String get onboardingQuestionsTitle;

  /// Markdown. The count is rounded down so it stays true across bank editions.
  ///
  /// In es, this message translates to:
  /// **'Prepara el examen de Enfermería con las 500+ preguntas oficiales del **Servicio Canario de la Salud**.'**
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
  /// **'Haz simulacros de {questionCount} preguntas al azar y mira cómo sube tu nota.'**
  String onboardingExamBody(int questionCount);

  /// No description provided for @studyTipReadTheEndingTitle.
  ///
  /// In es, this message translates to:
  /// **'Lee el final: 1 de cada 3 pide la incorrecta'**
  String get studyTipReadTheEndingTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Muchas preguntas terminan con «señale la opción **INCORRECTA**» o «**excepto**». Léelo antes que las opciones: en esas preguntas, la respuesta es la afirmación falsa.'**
  String get studyTipReadTheEndingBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'196 de las 540 preguntas oficiales, un 36 %.'**
  String get studyTipReadTheEndingEvidence;

  /// No description provided for @studyTipAllCorrectOptionTitle.
  ///
  /// In es, this message translates to:
  /// **'«Todas son correctas» suele ser la buena'**
  String get studyTipAllCorrectOptionTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Cuando aparece entre las opciones, es la respuesta correcta **4 de cada 5 veces**. Si dudas entre ella y otra, apuesta por ella.'**
  String get studyTipAllCorrectOptionBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correcta en el 81 % de las 58 preguntas oficiales que la tienen.'**
  String get studyTipAllCorrectOptionEvidence;

  /// No description provided for @studyTipLongestAnswerTitle.
  ///
  /// In es, this message translates to:
  /// **'La respuesta más larga suele ser la buena'**
  String get studyTipLongestAnswerTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Cuando la pregunta pide la opción correcta, la más larga acierta **casi la mitad de las veces**. Si es claramente la más larga, **6 de cada 10**.'**
  String get studyTipLongestAnswerBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correcta en el 48 % de 130 preguntas, y en el 59 % de 87 cuando es al menos un 30 % más larga que la siguiente.'**
  String get studyTipLongestAnswerEvidence;

  /// No description provided for @studyTipShortestAnswerTitle.
  ///
  /// In es, this message translates to:
  /// **'Descarta la respuesta más corta'**
  String get studyTipShortestAnswerTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Cuando la pregunta pide la opción correcta, la más corta solo acierta **1 de cada 7 veces**.'**
  String get studyTipShortestAnswerBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correcta en el 13 % de 104 preguntas, frente al 25 % por azar.'**
  String get studyTipShortestAnswerEvidence;

  /// No description provided for @studyTipFrequentTopicsTitle.
  ///
  /// In es, this message translates to:
  /// **'Los temas que más se repiten'**
  String get studyTipFrequentTopicsTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'- **Vacunas**: 18 preguntas.\n- **Continuidad de cuidados**: 13.\n- **Violencia de género** (Ley Orgánica 1/2004): 12.\n- **Plan de Calidad del SNS**: 11.\n- **Sondajes**: 10.'**
  String get studyTipFrequentTopicsBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Preguntas que mencionan cada tema, de las 540 oficiales.'**
  String get studyTipFrequentTopicsEvidence;

  /// No description provided for @studyTipNursingModelsTitle.
  ///
  /// In es, this message translates to:
  /// **'Los modelos enfermeros pesan poco'**
  String get studyTipNursingModelsTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'**Marjory Gordon** aparece en 5 preguntas, la **NANDA** y **Virginia Henderson** en 3 y **Dorothea Orem** en 2. Repásalos, pero no les dediques más tiempo que a las vacunas.'**
  String get studyTipNursingModelsBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'De las 540 preguntas oficiales.'**
  String get studyTipNursingModelsEvidence;

  /// No description provided for @studyTipAnswerLetterTitle.
  ///
  /// In es, this message translates to:
  /// **'La D no acierta más por ser la D'**
  String get studyTipAnswerLetterTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'La **D** es la correcta algo más a menudo, pero solo porque ahí suele estar «Todas son correctas». Sin esa opción, **ninguna letra destaca**.'**
  String get studyTipAnswerLetterBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Sin «todas» ni «ninguna», la D es la correcta en el 22 % de 454 preguntas.'**
  String get studyTipAnswerLetterEvidence;

  /// No description provided for @studyTipAbsoluteWordsTitle.
  ///
  /// In es, this message translates to:
  /// **'«Siempre» y «todos» no son siempre falsos'**
  String get studyTipAbsoluteWordsTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'En este banco, las respuestas con palabras absolutas **no fallan más** que las demás. No las descartes solo por eso.'**
  String get studyTipAbsoluteWordsBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correctas el 37 % de 76 respuestas, frente al 25 % por azar.'**
  String get studyTipAbsoluteWordsEvidence;

  /// No description provided for @studyTipHedgeWordsTitle.
  ///
  /// In es, this message translates to:
  /// **'«Puede» no delata la correcta'**
  String get studyTipHedgeWordsTitle;

  /// Markdown.
  ///
  /// In es, this message translates to:
  /// **'Se dice que las respuestas matizadas suelen ser ciertas. Aquí **no aciertan más** que las demás.'**
  String get studyTipHedgeWordsBody;

  /// Markdown. What the tip rests on: keep the figures in step with the bank's analysis report.
  ///
  /// In es, this message translates to:
  /// **'Correctas el 21 % de 62 respuestas, frente al 25 % por azar.'**
  String get studyTipHedgeWordsEvidence;
}

class _ScsLocalizationsDelegate
    extends LocalizationsDelegate<ScsLocalizations> {
  const _ScsLocalizationsDelegate();

  @override
  Future<ScsLocalizations> load(Locale locale) {
    return SynchronousFuture<ScsLocalizations>(lookupScsLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_ScsLocalizationsDelegate old) => false;
}

ScsLocalizations lookupScsLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return ScsLocalizationsEs();
  }

  throw FlutterError(
    'ScsLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
