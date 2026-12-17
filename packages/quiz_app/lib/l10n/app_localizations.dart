import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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

  /// No description provided for @allSections.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get allSections;

  /// No description provided for @sectionSelectionHeading.
  ///
  /// In es, this message translates to:
  /// **'¿Qué quieres practicar?'**
  String get sectionSelectionHeading;

  /// No description provided for @sectionSelectionAllTitle.
  ///
  /// In es, this message translates to:
  /// **'Todas las materias'**
  String get sectionSelectionAllTitle;

  /// No description provided for @sectionSelectionAllSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Preguntas de todo el temario'**
  String get sectionSelectionAllSubtitle;

  /// No description provided for @sectionSelectionListTitle.
  ///
  /// In es, this message translates to:
  /// **'Por materia'**
  String get sectionSelectionListTitle;

  /// Under a section's name when choosing what to practice.
  ///
  /// In es, this message translates to:
  /// **'{correct} de {total} correctas'**
  String sectionSelectionCorrectOfTotal(int correct, int total);

  /// No description provided for @homeProgressTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu progreso'**
  String get homeProgressTitle;

  /// Under the big number of correct questions on home.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{correcta} other{correctas}} de {total}'**
  String homeCorrectOfTotal(int count, int total);

  /// No description provided for @homePracticeSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Practicar'**
  String get homePracticeSectionTitle;

  /// No description provided for @homeReviewSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Vuelven hasta que las aciertes'**
  String get homeReviewSubtitle;

  /// No description provided for @homePendingSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Las que aún no has respondido'**
  String get homePendingSubtitle;

  /// No description provided for @homeSimulacroSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Preguntas como en el examen'**
  String get homeSimulacroSubtitle;

  /// No description provided for @answerHistoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get answerHistoryTitle;

  /// No description provided for @answerHistoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no has respondido ninguna pregunta.'**
  String get answerHistoryEmpty;

  /// No description provided for @answerHistoryLoadFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el historial.'**
  String get answerHistoryLoadFailure;

  /// No description provided for @answerHistoryLoadMore.
  ///
  /// In es, this message translates to:
  /// **'Cargar más'**
  String get answerHistoryLoadMore;

  /// No description provided for @answerHistorySelection.
  ///
  /// In es, this message translates to:
  /// **'Elegida: {answerText}'**
  String answerHistorySelection(String answerText);

  /// No description provided for @answerHistoryUnknownQuestion.
  ///
  /// In es, this message translates to:
  /// **'Pregunta no disponible'**
  String get answerHistoryUnknownQuestion;

  /// No description provided for @answerHistoryOnlyIncorrect.
  ///
  /// In es, this message translates to:
  /// **'Solo falladas'**
  String get answerHistoryOnlyIncorrect;

  /// No description provided for @answerHistoryNoIncorrect.
  ///
  /// In es, this message translates to:
  /// **'No hay respuestas falladas entre las cargadas.'**
  String get answerHistoryNoIncorrect;

  /// No description provided for @answerHistorySearchHint.
  ///
  /// In es, this message translates to:
  /// **'Palabras, norma o código'**
  String get answerHistorySearchHint;

  /// No description provided for @answerHistorySearchLabel.
  ///
  /// In es, this message translates to:
  /// **'Buscar en tus respuestas'**
  String get answerHistorySearchLabel;

  /// No description provided for @answerHistorySearchClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar la búsqueda'**
  String get answerHistorySearchClear;

  /// No description provided for @answerHistorySearchFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la búsqueda.'**
  String get answerHistorySearchFailure;

  /// No description provided for @answerHistorySearchNoResults.
  ///
  /// In es, this message translates to:
  /// **'Ninguna de tus respuestas coincide con «{query}».'**
  String answerHistorySearchNoResults(String query);

  /// No description provided for @answerHistorySearchNoIncorrect.
  ///
  /// In es, this message translates to:
  /// **'Ninguna respuesta fallada de las cargadas coincide con «{query}».'**
  String answerHistorySearchNoIncorrect(String query);

  /// No description provided for @answerHistoryExamGroupTitle.
  ///
  /// In es, this message translates to:
  /// **'Simulacro · {score}'**
  String answerHistoryExamGroupTitle(String score);

  /// No description provided for @answerHistoryExamGroupAnswers.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 respuesta} other{{count} respuestas}}'**
  String answerHistoryExamGroupAnswers(int count);

  /// No description provided for @historyExamsTab.
  ///
  /// In es, this message translates to:
  /// **'Simulacros'**
  String get historyExamsTab;

  /// No description provided for @historyAnswersTab.
  ///
  /// In es, this message translates to:
  /// **'Respuestas'**
  String get historyAnswersTab;

  /// No description provided for @examHistoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no has terminado ningún simulacro. Los que termines a partir de ahora aparecerán aquí.'**
  String get examHistoryEmpty;

  /// No description provided for @examHistoryStartExam.
  ///
  /// In es, this message translates to:
  /// **'Hacer un simulacro'**
  String get examHistoryStartExam;

  /// No description provided for @examHistoryLoadFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el historial de simulacros.'**
  String get examHistoryLoadFailure;

  /// No description provided for @examResultLoadFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el simulacro.'**
  String get examResultLoadFailure;

  /// No description provided for @examScoreTrendTitle.
  ///
  /// In es, this message translates to:
  /// **'Evolución de la nota'**
  String get examScoreTrendTitle;

  /// No description provided for @examScoreTrendSemantics.
  ///
  /// In es, this message translates to:
  /// **'Evolución de la nota en los últimos {count} simulacros, del más antiguo al más reciente: {scores}.'**
  String examScoreTrendSemantics(int count, String scores);

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @accountSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get accountSectionTitle;

  /// No description provided for @accountDevices.
  ///
  /// In es, this message translates to:
  /// **'Dispositivos'**
  String get accountDevices;

  /// No description provided for @accountOpenSessions.
  ///
  /// In es, this message translates to:
  /// **'Sesiones abiertas'**
  String get accountOpenSessions;

  /// No description provided for @accountDevicesFull.
  ///
  /// In es, this message translates to:
  /// **'Puedes usar tu cuenta en {limit} dispositivos a la vez. Para entrar en otro, cierra sesión en uno de ellos.'**
  String accountDevicesFull(int limit);

  /// No description provided for @accountDeviceLimit.
  ///
  /// In es, this message translates to:
  /// **'Puedes usar tu cuenta en {limit} dispositivos a la vez.'**
  String accountDeviceLimit(int limit);

  /// No description provided for @accountSlotCount.
  ///
  /// In es, this message translates to:
  /// **'de {limit}'**
  String accountSlotCount(int limit);

  /// No description provided for @accountCurrentDevice.
  ///
  /// In es, this message translates to:
  /// **'Este'**
  String get accountCurrentDevice;

  /// No description provided for @accountSessionStarted.
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada el {date}'**
  String accountSessionStarted(String date);

  /// No description provided for @accountEmptySlot.
  ///
  /// In es, this message translates to:
  /// **'Hueco libre'**
  String get accountEmptySlot;

  /// No description provided for @accountEmptySlotHint.
  ///
  /// In es, this message translates to:
  /// **'Entra con tu cuenta en otro dispositivo.'**
  String get accountEmptySlotHint;

  /// No description provided for @accountCloseOthers.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión en los demás'**
  String get accountCloseOthers;

  /// No description provided for @accountChangesLeft.
  ///
  /// In es, this message translates to:
  /// **'Puedes cambiar de dispositivo {limit} veces al mes. {remaining, plural, =0{No te quedan cambios.} =1{Te queda 1.} other{Te quedan {remaining}.}}'**
  String accountChangesLeft(int limit, int remaining);

  /// No description provided for @accountPremiumExpiry.
  ///
  /// In es, this message translates to:
  /// **'Hasta el {date} · No se renueva solo'**
  String accountPremiumExpiry(String date);

  /// No description provided for @accountPremiumYear.
  ///
  /// In es, this message translates to:
  /// **'Premium · 1 año'**
  String get accountPremiumYear;

  /// No description provided for @accountPaidAt.
  ///
  /// In es, this message translates to:
  /// **'Pagado el {date} en {store}'**
  String accountPaidAt(String date, String store);

  /// No description provided for @accountRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar compras'**
  String get accountRestore;

  /// No description provided for @accountAccessMethod.
  ///
  /// In es, this message translates to:
  /// **'Método de acceso'**
  String get accountAccessMethod;

  /// No description provided for @accountEmailMethod.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get accountEmailMethod;

  /// No description provided for @accountGoogleMethod.
  ///
  /// In es, this message translates to:
  /// **'Google'**
  String get accountGoogleMethod;

  /// No description provided for @accountLocalSignOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión en este dispositivo'**
  String get accountLocalSignOut;

  /// No description provided for @accountLocalSignOutHint.
  ///
  /// In es, this message translates to:
  /// **'Tu Premium sigue vinculado a tu cuenta.'**
  String get accountLocalSignOutHint;

  /// No description provided for @accountDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get accountDelete;

  /// No description provided for @accountDeleteHint.
  ///
  /// In es, this message translates to:
  /// **'Elimina tu cuenta y desvincula tus dispositivos.'**
  String get accountDeleteHint;

  /// No description provided for @accountConfirmDelete.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar tu cuenta?'**
  String get accountConfirmDelete;

  /// No description provided for @accountConfirmSignOut.
  ///
  /// In es, this message translates to:
  /// **'¿Cerrar sesión en este dispositivo?'**
  String get accountConfirmSignOut;

  /// No description provided for @guestAccount.
  ///
  /// In es, this message translates to:
  /// **'Invitado'**
  String get guestAccount;

  /// No description provided for @anonymousSession.
  ///
  /// In es, this message translates to:
  /// **'Sesión anónima'**
  String get anonymousSession;

  /// No description provided for @signedInAccount.
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada'**
  String get signedInAccount;

  /// No description provided for @accountLoadFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo acceder a tu cuenta.'**
  String get accountLoadFailure;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get signOut;

  /// No description provided for @signingOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrando sesión…'**
  String get signingOut;

  /// No description provided for @signOutFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cerrar la sesión. Inténtalo de nuevo.'**
  String get signOutFailure;

  /// No description provided for @studySectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Estudio'**
  String get studySectionTitle;

  /// No description provided for @informationSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Información'**
  String get informationSectionTitle;

  /// No description provided for @developerOptionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Opciones de desarrollador'**
  String get developerOptionsTitle;

  /// No description provided for @appVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión'**
  String get appVersion;

  /// No description provided for @questionCredits.
  ///
  /// In es, this message translates to:
  /// **'Fuente de las preguntas'**
  String get questionCredits;

  /// No description provided for @shuffleAnswersTitle.
  ///
  /// In es, this message translates to:
  /// **'Aleatorización inteligente de respuestas'**
  String get shuffleAnswersTitle;

  /// No description provided for @shuffleAnswersSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Mezcla el orden de las respuestas, si la pregunta lo permite, para que no las memorices por su posición.'**
  String get shuffleAnswersSubtitle;

  /// No description provided for @resetProgress.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar progreso'**
  String get resetProgress;

  /// No description provided for @resetProgressSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Borra tus respuestas, estadísticas y simulacros.'**
  String get resetProgressSubtitle;

  /// No description provided for @resetProgressConfirmationTitle.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar progreso'**
  String get resetProgressConfirmationTitle;

  /// No description provided for @resetProgressConfirmationMessage.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán tus respuestas, estadísticas y simulacros. Esta acción no se puede deshacer.'**
  String get resetProgressConfirmationMessage;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @progressReset.
  ///
  /// In es, this message translates to:
  /// **'Progreso reiniciado'**
  String get progressReset;

  /// No description provided for @progressResetFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo reiniciar el progreso.'**
  String get progressResetFailure;

  /// No description provided for @startSimulacro.
  ///
  /// In es, this message translates to:
  /// **'Simulacro'**
  String get startSimulacro;

  /// No description provided for @correctQuestions.
  ///
  /// In es, this message translates to:
  /// **'Correctas'**
  String get correctQuestions;

  /// No description provided for @questionsToReview.
  ///
  /// In es, this message translates to:
  /// **'Por repasar'**
  String get questionsToReview;

  /// No description provided for @reviewPracticeTitle.
  ///
  /// In es, this message translates to:
  /// **'Por repasar'**
  String get reviewPracticeTitle;

  /// No description provided for @pendingQuestions.
  ///
  /// In es, this message translates to:
  /// **'Pendientes'**
  String get pendingQuestions;

  /// No description provided for @homeLoadFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el progreso.'**
  String get homeLoadFailure;

  /// No description provided for @practiceLoadFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar las preguntas.'**
  String get practiceLoadFailure;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @questionProgress.
  ///
  /// In es, this message translates to:
  /// **'Pregunta {currentQuestionNumber} de {questionCount}'**
  String questionProgress(int currentQuestionNumber, int questionCount);

  /// No description provided for @questionProgressStatus.
  ///
  /// In es, this message translates to:
  /// **'Pregunta {currentQuestionNumber} de {questionCount}: {status}'**
  String questionProgressStatus(
    int currentQuestionNumber,
    int questionCount,
    String status,
  );

  /// No description provided for @questionNavigationTitle.
  ///
  /// In es, this message translates to:
  /// **'Preguntas'**
  String get questionNavigationTitle;

  /// No description provided for @questionNavigationOpen.
  ///
  /// In es, this message translates to:
  /// **'Ver preguntas'**
  String get questionNavigationOpen;

  /// No description provided for @questionNavigationQuestion.
  ///
  /// In es, this message translates to:
  /// **'Pregunta {questionNumber}'**
  String questionNavigationQuestion(int questionNumber);

  /// No description provided for @exitSimulacro.
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get exitSimulacro;

  /// No description provided for @correctAnswerFeedbackTitle.
  ///
  /// In es, this message translates to:
  /// **'Correcta'**
  String get correctAnswerFeedbackTitle;

  /// No description provided for @incorrectAnswerFeedbackTitle.
  ///
  /// In es, this message translates to:
  /// **'Incorrecta'**
  String get incorrectAnswerFeedbackTitle;

  /// No description provided for @incorrectAnswerVerdict.
  ///
  /// In es, this message translates to:
  /// **'Incorrecta · Era la {optionCode}'**
  String incorrectAnswerVerdict(String optionCode);

  /// No description provided for @answerOptionSemantics.
  ///
  /// In es, this message translates to:
  /// **'Opción {optionCode}: {answerText}'**
  String answerOptionSemantics(String optionCode, String answerText);

  /// No description provided for @selectedAnswerSemantics.
  ///
  /// In es, this message translates to:
  /// **'Elegida'**
  String get selectedAnswerSemantics;

  /// No description provided for @correctAnswer.
  ///
  /// In es, this message translates to:
  /// **'Respuesta correcta: {optionCode}. {answerText}'**
  String correctAnswer(String optionCode, String answerText);

  /// No description provided for @questionReference.
  ///
  /// In es, this message translates to:
  /// **'Norma: {reference}'**
  String questionReference(String reference);

  /// No description provided for @nextQuestion.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get nextQuestion;

  /// No description provided for @previousQuestion.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get previousQuestion;

  /// No description provided for @restartPractice.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar'**
  String get restartPractice;

  /// No description provided for @finishPractice.
  ///
  /// In es, this message translates to:
  /// **'Finalizar'**
  String get finishPractice;

  /// No description provided for @scorePill.
  ///
  /// In es, this message translates to:
  /// **'{correctCount}/{answeredQuestionCount} ({scorePercentage}%)'**
  String scorePill(
    int correctCount,
    int answeredQuestionCount,
    int scorePercentage,
  );

  /// No description provided for @scorePillCompact.
  ///
  /// In es, this message translates to:
  /// **'{correctCount}/{answeredQuestionCount}'**
  String scorePillCompact(int correctCount, int answeredQuestionCount);

  /// No description provided for @scoreSemantics.
  ///
  /// In es, this message translates to:
  /// **'Puntuación: {correctCount} correctas de {answeredQuestionCount} respondidas, {scorePercentage}%.'**
  String scoreSemantics(
    int correctCount,
    int answeredQuestionCount,
    int scorePercentage,
  );

  /// No description provided for @elapsedTimeSemantics.
  ///
  /// In es, this message translates to:
  /// **'Tiempo transcurrido: {duration}'**
  String elapsedTimeSemantics(String duration);

  /// No description provided for @homeProgressSemantics.
  ///
  /// In es, this message translates to:
  /// **'Progreso: {correctCount} correctas, {incorrectCount} por repasar y {unansweredCount} pendientes.'**
  String homeProgressSemantics(
    int correctCount,
    int incorrectCount,
    int unansweredCount,
  );

  /// No description provided for @noQuestionsAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay preguntas disponibles.'**
  String get noQuestionsAvailable;

  /// No description provided for @practiceSummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Resultado del simulacro'**
  String get practiceSummaryTitle;

  /// No description provided for @practiceSummaryElapsedTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo empleado: {duration}'**
  String practiceSummaryElapsedTime(String duration);

  /// No description provided for @practiceSummaryQuestionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Detalle de respuestas'**
  String get practiceSummaryQuestionsTitle;

  /// No description provided for @practiceSummaryUnanswered.
  ///
  /// In es, this message translates to:
  /// **'Sin responder'**
  String get practiceSummaryUnanswered;

  /// No description provided for @practiceSummaryCorrectAnswer.
  ///
  /// In es, this message translates to:
  /// **'Correcta: {answerText}'**
  String practiceSummaryCorrectAnswer(String answerText);

  /// No description provided for @answeredQuestionStatus.
  ///
  /// In es, this message translates to:
  /// **'Respondida'**
  String get answeredQuestionStatus;

  /// No description provided for @backToHome.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio'**
  String get backToHome;

  /// No description provided for @backToAnswerHistory.
  ///
  /// In es, this message translates to:
  /// **'Volver al historial'**
  String get backToAnswerHistory;

  /// No description provided for @mistakeReviewTitle.
  ///
  /// In es, this message translates to:
  /// **'Repasar falladas'**
  String get mistakeReviewTitle;

  /// No description provided for @practiceSummaryReviewMistakes.
  ///
  /// In es, this message translates to:
  /// **'Repasar falladas'**
  String get practiceSummaryReviewMistakes;

  /// No description provided for @practiceSummaryRetakeExam.
  ///
  /// In es, this message translates to:
  /// **'Repetir simulacro'**
  String get practiceSummaryRetakeExam;

  /// No description provided for @examResultSaveFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el simulacro en el historial.'**
  String get examResultSaveFailure;

  /// No description provided for @replayOnboarding.
  ///
  /// In es, this message translates to:
  /// **'Ver introducción'**
  String get replayOnboarding;

  /// No description provided for @replayOnboardingSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Solo visible en modo depuración.'**
  String get replayOnboardingSubtitle;

  /// A developer option in the settings: which purchases the app pretends the user has, to test paid features.
  ///
  /// In es, this message translates to:
  /// **'Probar como'**
  String get entitlementOverrideTitle;

  /// No description provided for @entitlementOverrideSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cambia lo que la app cree que has comprado, para probar las funciones de pago. Solo en modo depuración.'**
  String get entitlementOverrideSubtitle;

  /// Segment of the developer option: use what the user really bought.
  ///
  /// In es, this message translates to:
  /// **'Real'**
  String get entitlementOverrideReal;

  /// Segment of the developer option: pretend the user bought nothing.
  ///
  /// In es, this message translates to:
  /// **'Gratis'**
  String get entitlementOverrideNone;

  /// The name of the Premium purchase.
  ///
  /// In es, this message translates to:
  /// **'Premium'**
  String get entitlementPremium;

  /// No description provided for @onboardingSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get onboardingNext;

  /// No description provided for @onboardingBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get onboardingBack;

  /// No description provided for @onboardingStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar a practicar'**
  String get onboardingStart;

  /// No description provided for @onboardingAnswerShuffleTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Mezclamos las respuestas?'**
  String get onboardingAnswerShuffleTitle;

  /// No description provided for @onboardingAnswerShuffleBody.
  ///
  /// In es, this message translates to:
  /// **'Así aprendes la respuesta, no su posición. Puedes cambiarlo en Ajustes.'**
  String get onboardingAnswerShuffleBody;

  /// No description provided for @onboardingAnswerShuffleSwitch.
  ///
  /// In es, this message translates to:
  /// **'Mezclar las respuestas'**
  String get onboardingAnswerShuffleSwitch;

  /// No description provided for @onboardingAnswerShuffleRecommended.
  ///
  /// In es, this message translates to:
  /// **'Recomendado'**
  String get onboardingAnswerShuffleRecommended;

  /// No description provided for @onboardingPageIndicatorSemantics.
  ///
  /// In es, this message translates to:
  /// **'Página {current} de {total}'**
  String onboardingPageIndicatorSemantics(int current, int total);

  /// No description provided for @questionSearchTitle.
  ///
  /// In es, this message translates to:
  /// **'Buscar preguntas'**
  String get questionSearchTitle;

  /// No description provided for @questionSearchFieldHint.
  ///
  /// In es, this message translates to:
  /// **'Palabras, norma o código'**
  String get questionSearchFieldHint;

  /// No description provided for @questionSearchClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar la búsqueda'**
  String get questionSearchClear;

  /// No description provided for @questionSearchPreparing.
  ///
  /// In es, this message translates to:
  /// **'Preparando la búsqueda…'**
  String get questionSearchPreparing;

  /// No description provided for @questionSearchPreparationFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo preparar la búsqueda.'**
  String get questionSearchPreparationFailure;

  /// No description provided for @questionSearchIdle.
  ///
  /// In es, this message translates to:
  /// **'Busca por palabras del enunciado o de las respuestas, por norma (por ejemplo, Ley 16/1987) o por código de pregunta.'**
  String get questionSearchIdle;

  /// No description provided for @questionSearchNoResults.
  ///
  /// In es, this message translates to:
  /// **'Ninguna pregunta contiene «{query}».'**
  String questionSearchNoResults(String query);

  /// No description provided for @questionSearchFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la búsqueda.'**
  String get questionSearchFailure;

  /// No description provided for @questionSearchLoadMore.
  ///
  /// In es, this message translates to:
  /// **'Cargar más'**
  String get questionSearchLoadMore;

  /// No description provided for @backToSearch.
  ///
  /// In es, this message translates to:
  /// **'Volver a la búsqueda'**
  String get backToSearch;

  /// No description provided for @officialExamName.
  ///
  /// In es, this message translates to:
  /// **'Examen oficial'**
  String get officialExamName;

  /// No description provided for @officialExamLocked.
  ///
  /// In es, this message translates to:
  /// **'Como en el examen. No se puede modificar.'**
  String get officialExamLocked;

  /// Above the start button of the simulacro setup, when the chosen option is limited for a user without Premium. Markdown. The name is the option's, such as Examen oficial or a preset's, already escaped for markdown.
  ///
  /// In es, this message translates to:
  /// **'{remaining, plural, =1{Te queda **1 de {limit}** simulacros gratis de **{name}**} other{Te quedan **{remaining} de {limit}** simulacros gratis de **{name}**}}'**
  String simulacroSetupFreeUsesLeft(int remaining, int limit, String name);

  /// Above the start button of the simulacro setup, when the chosen option needs Premium because the user spent every free one. Markdown. The name is the option's, already escaped for markdown.
  ///
  /// In es, this message translates to:
  /// **'{limit, plural, =1{Has hecho tu simulacro gratis de **{name}**} other{Has hecho tus **{limit}** simulacros gratis de **{name}**}}'**
  String simulacroSetupFreeUsesSpent(int limit, String name);

  /// No description provided for @examQuestionCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 pregunta} other{{count} preguntas}}'**
  String examQuestionCount(int count);

  /// No description provided for @examFeedbackImmediateShort.
  ///
  /// In es, this message translates to:
  /// **'corrección al momento'**
  String get examFeedbackImmediateShort;

  /// No description provided for @examFeedbackEndOfExamShort.
  ///
  /// In es, this message translates to:
  /// **'corrección al final'**
  String get examFeedbackEndOfExamShort;

  /// No description provided for @examSettingsSummary.
  ///
  /// In es, this message translates to:
  /// **'{questionCount} · {feedback}'**
  String examSettingsSummary(String questionCount, String feedback);

  /// No description provided for @simulacroSetupTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo simulacro'**
  String get simulacroSetupTitle;

  /// No description provided for @simulacroSetupStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get simulacroSetupStart;

  /// No description provided for @simulacroSetupSearchSummary.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 pregunta coincide} other{{count} preguntas coinciden}} con «{text}».'**
  String simulacroSetupSearchSummary(int count, String text);

  /// No description provided for @simulacroSetupAllMatches.
  ///
  /// In es, this message translates to:
  /// **'Todas las coincidencias'**
  String get simulacroSetupAllMatches;

  /// No description provided for @simulacroSetupNotEnoughQuestions.
  ///
  /// In es, this message translates to:
  /// **'No hay suficientes preguntas'**
  String get simulacroSetupNotEnoughQuestions;

  /// No description provided for @simulacroSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Simulacros'**
  String get simulacroSectionTitle;

  /// No description provided for @examPresetsTitle.
  ///
  /// In es, this message translates to:
  /// **'Plantillas de simulacro'**
  String get examPresetsTitle;

  /// No description provided for @examPresetsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige cuántas preguntas tiene cada simulacro, cuándo ves si aciertas, qué preguntas salen y cuánto puntúa cada respuesta.'**
  String get examPresetsSubtitle;

  /// No description provided for @examPresetsNew.
  ///
  /// In es, this message translates to:
  /// **'Nueva plantilla'**
  String get examPresetsNew;

  /// No description provided for @examPresetsRestoreDefaults.
  ///
  /// In es, this message translates to:
  /// **'Restaurar predeterminadas'**
  String get examPresetsRestoreDefaults;

  /// No description provided for @examPresetsRestoreConfirmationTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Restaurar las plantillas predeterminadas?'**
  String get examPresetsRestoreConfirmationTitle;

  /// No description provided for @examPresetsRestoreConfirmationMessage.
  ///
  /// In es, this message translates to:
  /// **'Las plantillas que vienen con la app vuelven a ser como eran. Las tuyas se quedan como están.'**
  String get examPresetsRestoreConfirmationMessage;

  /// No description provided for @examPresetsRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar'**
  String get examPresetsRestore;

  /// No description provided for @examPresetsRestored.
  ///
  /// In es, this message translates to:
  /// **'Plantillas restauradas.'**
  String get examPresetsRestored;

  /// No description provided for @examPresetsEmpty.
  ///
  /// In es, this message translates to:
  /// **'No tienes plantillas. Crea una o restaura las predeterminadas.'**
  String get examPresetsEmpty;

  /// No description provided for @examPresetsLoadFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar las plantillas.'**
  String get examPresetsLoadFailure;

  /// No description provided for @examPresetsWriteFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el cambio.'**
  String get examPresetsWriteFailure;

  /// No description provided for @examPresetEditorEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar plantilla'**
  String get examPresetEditorEditTitle;

  /// No description provided for @examPresetNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get examPresetNameLabel;

  /// No description provided for @examPresetQuestionCountLabel.
  ///
  /// In es, this message translates to:
  /// **'Número de preguntas'**
  String get examPresetQuestionCountLabel;

  /// No description provided for @examPresetQuestionCountError.
  ///
  /// In es, this message translates to:
  /// **'Escribe un número del 1 al {max}.'**
  String examPresetQuestionCountError(int max);

  /// No description provided for @examPresetSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get examPresetSave;

  /// No description provided for @examPresetNameOptionalLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre (opcional)'**
  String get examPresetNameOptionalLabel;

  /// Label of the editor group with how many questions there are and which come out.
  ///
  /// In es, this message translates to:
  /// **'Qué preguntas'**
  String get examPresetQuestionsSection;

  /// Label of the editor group with the feedback, the scoring and the definitions of terms.
  ///
  /// In es, this message translates to:
  /// **'Durante el simulacro'**
  String get examPresetDuringExamSection;

  /// Above the number of questions in the editor, such as "30 preguntas".
  ///
  /// In es, this message translates to:
  /// **'Cuántas'**
  String get examPresetQuestionCountRowLabel;

  /// Above which questions come out in the editor, such as "De todo el temario".
  ///
  /// In es, this message translates to:
  /// **'Cuáles salen'**
  String get examPresetDrawRowLabel;

  /// Above when the answers are corrected in the editor: "Al final" or "En cada pregunta".
  ///
  /// In es, this message translates to:
  /// **'Ves si aciertas'**
  String get examPresetFeedbackRowLabel;

  /// No description provided for @examPresetTermDefinitionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Definiciones de términos'**
  String get examPresetTermDefinitionsTitle;

  /// Below «Definiciones de términos» in the preset editor, while its switch is on.
  ///
  /// In es, this message translates to:
  /// **'Toca un término subrayado para ver qué significa.'**
  String get examPresetTermDefinitionsOn;

  /// Below «Definiciones de términos» in the preset editor, while its switch is off.
  ///
  /// In es, this message translates to:
  /// **'Los términos salen sin definiciones.'**
  String get examPresetTermDefinitionsOff;

  /// Tag on a rule of the preset that differs from the official exam.
  ///
  /// In es, this message translates to:
  /// **'Cambiado'**
  String get examPresetChanged;

  /// No description provided for @examPresetSheetDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get examPresetSheetDone;

  /// No description provided for @examPresetQuestionCountSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuántas preguntas'**
  String get examPresetQuestionCountSheetTitle;

  /// Below the big number of questions in its sheet.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{pregunta} other{preguntas}}'**
  String examPresetQuestionCountUnit(int count);

  /// No description provided for @examPresetQuestionCountDecrease.
  ///
  /// In es, this message translates to:
  /// **'Menos preguntas'**
  String get examPresetQuestionCountDecrease;

  /// No description provided for @examPresetQuestionCountIncrease.
  ///
  /// In es, this message translates to:
  /// **'Más preguntas'**
  String get examPresetQuestionCountIncrease;

  /// No description provided for @examPresetOfficialQuestionCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{El examen oficial tiene 1.} other{El examen oficial tiene {count}.}}'**
  String examPresetOfficialQuestionCount(int count);

  /// No description provided for @examPresetFeedbackSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuándo ves si aciertas'**
  String get examPresetFeedbackSheetTitle;

  /// No description provided for @examPresetFeedbackEndOfExamDescription.
  ///
  /// In es, this message translates to:
  /// **'Como en el examen: ves qué acertaste al terminar.'**
  String get examPresetFeedbackEndOfExamDescription;

  /// No description provided for @examPresetFeedbackImmediateDescription.
  ///
  /// In es, this message translates to:
  /// **'Ves la respuesta correcta nada más contestar. Bueno para estudiar.'**
  String get examPresetFeedbackImmediateDescription;

  /// One part of the scoring in the editor, such as "+1 (Acierto)". The parts are joined with commas.
  ///
  /// In es, this message translates to:
  /// **'{points} ({answer})'**
  String examPresetScoringPart(String points, String answer);

  /// No description provided for @examPresetOfficialScoring.
  ///
  /// In es, this message translates to:
  /// **'En el examen oficial: {correct}, {incorrect} y {unanswered}.'**
  String examPresetOfficialScoring(
    String correct,
    String incorrect,
    String unanswered,
  );

  /// No description provided for @examPresetDrawBalancedTitle.
  ///
  /// In es, this message translates to:
  /// **'De todo el temario'**
  String get examPresetDrawBalancedTitle;

  /// No description provided for @examPresetDrawBalancedDescription.
  ///
  /// In es, this message translates to:
  /// **'Al azar y repartidas por temas, como en el examen.'**
  String get examPresetDrawBalancedDescription;

  /// No description provided for @examPresetDrawUnansweredFirstTitle.
  ///
  /// In es, this message translates to:
  /// **'Las que no has hecho'**
  String get examPresetDrawUnansweredFirstTitle;

  /// No description provided for @examPresetDrawUnansweredFirstDescription.
  ///
  /// In es, this message translates to:
  /// **'Primero las que nunca has respondido.'**
  String get examPresetDrawUnansweredFirstDescription;

  /// No description provided for @examPresetDrawMistakesFirstTitle.
  ///
  /// In es, this message translates to:
  /// **'Las que fallaste'**
  String get examPresetDrawMistakesFirstTitle;

  /// No description provided for @examPresetDrawMistakesFirstDescription.
  ///
  /// In es, this message translates to:
  /// **'Primero las que fallaste y aún no has vuelto a acertar.'**
  String get examPresetDrawMistakesFirstDescription;

  /// Below the choices of which questions come out, said once for the two that favor some questions.
  ///
  /// In es, this message translates to:
  /// **'Si no hay bastantes, se completa con otras.'**
  String get examPresetDrawFallback;

  /// Above the save button of a new simulacro preset, when the app sells saving your own presets with Premium.
  ///
  /// In es, this message translates to:
  /// **'Guardar tus propias plantillas es Premium.'**
  String get examPresetSavePremium;

  /// Above the save button of a simulacro preset that exists, when the app sells changing presets with Premium.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios en las plantillas es Premium.'**
  String get examPresetSaveChangesPremium;

  /// No description provided for @examPresetPointsDecrease.
  ///
  /// In es, this message translates to:
  /// **'Menos'**
  String get examPresetPointsDecrease;

  /// No description provided for @examPresetPointsIncrease.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get examPresetPointsIncrease;

  /// No description provided for @examPresetDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar plantilla'**
  String get examPresetDelete;

  /// No description provided for @examPresetDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get examPresetDeleteConfirm;

  /// No description provided for @examPresetDeleteConfirmationTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar «{name}»?'**
  String examPresetDeleteConfirmationTitle(String name);

  /// No description provided for @examPresetDeleteConfirmationMessage.
  ///
  /// In es, this message translates to:
  /// **'Los simulacros que ya hiciste con ella se quedan en el historial.'**
  String get examPresetDeleteConfirmationMessage;

  /// No description provided for @questionSearchStartSimulacro.
  ///
  /// In es, this message translates to:
  /// **'Simulacro con estos resultados'**
  String get questionSearchStartSimulacro;

  /// No description provided for @examHistorySearchOrigin.
  ///
  /// In es, this message translates to:
  /// **'Búsqueda: «{text}»'**
  String examHistorySearchOrigin(String text);

  /// No description provided for @exitSimulacroDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué quieres hacer con el simulacro?'**
  String get exitSimulacroDialogTitle;

  /// No description provided for @exitSimulacroDialogMessage.
  ///
  /// In es, this message translates to:
  /// **'Si lo pausas, podrás continuarlo más tarde donde lo dejas. Si lo descartas, tus respuestas siguen contando para tu progreso, pero no se guardará en el historial.'**
  String get exitSimulacroDialogMessage;

  /// No description provided for @exitSimulacroPause.
  ///
  /// In es, this message translates to:
  /// **'Pausar y salir'**
  String get exitSimulacroPause;

  /// No description provided for @exitSimulacroDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar intento'**
  String get exitSimulacroDiscard;

  /// No description provided for @pendingSimulacroTitle.
  ///
  /// In es, this message translates to:
  /// **'Simulacro sin terminar'**
  String get pendingSimulacroTitle;

  /// No description provided for @pendingSimulacroProgress.
  ///
  /// In es, this message translates to:
  /// **'{answeredCount} de {questionCount} respondidas · {elapsedTime}'**
  String pendingSimulacroProgress(
    int answeredCount,
    int questionCount,
    String elapsedTime,
  );

  /// No description provided for @pendingSimulacroResume.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get pendingSimulacroResume;

  /// No description provided for @pendingSimulacroDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get pendingSimulacroDiscard;

  /// No description provided for @pendingSimulacroDiscardConfirmationTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar el simulacro sin terminar?'**
  String get pendingSimulacroDiscardConfirmationTitle;

  /// No description provided for @pendingSimulacroDiscardConfirmationMessage.
  ///
  /// In es, this message translates to:
  /// **'Tus respuestas siguen contando para tu progreso, pero el simulacro no se guardará en el historial.'**
  String get pendingSimulacroDiscardConfirmationMessage;

  /// No description provided for @pendingSimulacroReplaceConfirmationMessage.
  ///
  /// In es, this message translates to:
  /// **'Tienes un simulacro a medias ({answeredCount} de {questionCount} respondidas). Si empiezas otro, se descartará.'**
  String pendingSimulacroReplaceConfirmationMessage(
    int answeredCount,
    int questionCount,
  );

  /// No description provided for @pendingSimulacroReplaceConfirm.
  ///
  /// In es, this message translates to:
  /// **'Descartar y empezar'**
  String get pendingSimulacroReplaceConfirm;

  /// No description provided for @pendingSimulacroUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Las preguntas de ese simulacro ya no están en el banco, así que se ha descartado.'**
  String get pendingSimulacroUnavailable;

  /// No description provided for @examHistoryInProgressTitle.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get examHistoryInProgressTitle;

  /// What screen readers say for a term of a question's prompt that opens its definition.
  ///
  /// In es, this message translates to:
  /// **'{words}, ver definición'**
  String glossaryTermSemanticLabel(String words);

  /// Under a term's definition: what supports it, such as a clinical guideline.
  ///
  /// In es, this message translates to:
  /// **'Fuente: {source}'**
  String glossaryTermSource(String source);

  /// A section of the settings, about the glossary of the question bank.
  ///
  /// In es, this message translates to:
  /// **'Glosario'**
  String get glossarySectionTitle;

  /// No description provided for @glossaryTermsTitle.
  ///
  /// In es, this message translates to:
  /// **'Términos'**
  String get glossaryTermsTitle;

  /// Under the row that opens the glossary, in the settings.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 término con su definición} other{{count} términos con su definición}}'**
  String glossaryTermsSubtitle(int count);

  /// No description provided for @glossaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Glosario'**
  String get glossaryTitle;

  /// No description provided for @glossarySearchFieldHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar un término'**
  String get glossarySearchFieldHint;

  /// No description provided for @glossarySearchClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar la búsqueda'**
  String get glossarySearchClear;

  /// No description provided for @glossarySearchNoResults.
  ///
  /// In es, this message translates to:
  /// **'Ningún término contiene «{query}».'**
  String glossarySearchNoResults(String query);

  /// No description provided for @glossarySearchFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la búsqueda.'**
  String get glossarySearchFailure;

  /// No description provided for @glossarySearchLoadMore.
  ///
  /// In es, this message translates to:
  /// **'Cargar más'**
  String get glossarySearchLoadMore;

  /// Before the alias of a term that the search matched, such as «También: enfermedad pulmonar obstructiva crónica».
  ///
  /// In es, this message translates to:
  /// **'También: '**
  String get glossaryMatchedAlias;

  /// Label of a study tip that is a pattern of the answers which holds in the bank.
  ///
  /// In es, this message translates to:
  /// **'Truco'**
  String get studyTipKindTrick;

  /// Label of a study tip that debunks a popular pattern the bank does not support.
  ///
  /// In es, this message translates to:
  /// **'Mito'**
  String get studyTipKindMyth;

  /// Label of a study tip about the content of the bank, such as the laws most asked about.
  ///
  /// In es, this message translates to:
  /// **'Dato'**
  String get studyTipKindFact;

  /// The button that closes a study tip page.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get studyTipDismiss;

  /// After the points of a simulacro in its result, such as «28,25 de 40 puntos». The points come formatted.
  ///
  /// In es, this message translates to:
  /// **'de {maxPoints} puntos'**
  String examScoreMaxPoints(String maxPoints);

  /// No description provided for @examScoreDetails.
  ///
  /// In es, this message translates to:
  /// **'{scorePercentage}% · Tiempo empleado: {duration}'**
  String examScoreDetails(int scorePercentage, String duration);

  /// The score of a saved simulacro whose preset scores in points. The points come formatted.
  ///
  /// In es, this message translates to:
  /// **'{points} de {maxPoints} puntos ({scorePercentage}%)'**
  String examScoreResultPoints(
    String points,
    String maxPoints,
    int scorePercentage,
  );

  /// No description provided for @examScoringCorrectShort.
  ///
  /// In es, this message translates to:
  /// **'acierto {points}'**
  String examScoringCorrectShort(String points);

  /// No description provided for @examScoringIncorrectShort.
  ///
  /// In es, this message translates to:
  /// **'fallo {points}'**
  String examScoringIncorrectShort(String points);

  /// No description provided for @examScoringUnansweredShort.
  ///
  /// In es, this message translates to:
  /// **'en blanco {points}'**
  String examScoringUnansweredShort(String points);

  /// No description provided for @examDrawUnansweredFirstShort.
  ///
  /// In es, this message translates to:
  /// **'primero sin responder'**
  String get examDrawUnansweredFirstShort;

  /// No description provided for @examDrawMistakesFirstShort.
  ///
  /// In es, this message translates to:
  /// **'primero tus fallos'**
  String get examDrawMistakesFirstShort;

  /// The score of a simulacro in progress whose preset scores in points. The points come formatted.
  ///
  /// In es, this message translates to:
  /// **'{points} puntos'**
  String scorePillPoints(String points);

  /// No description provided for @scorePointsSemantics.
  ///
  /// In es, this message translates to:
  /// **'{points} puntos en {answeredCount, plural, =1{1 respuesta} other{{answeredCount} respuestas}}'**
  String scorePointsSemantics(String points, int answeredCount);

  /// What an answer added or took away, such as «−0,25 puntos».
  ///
  /// In es, this message translates to:
  /// **'{points} puntos'**
  String answerPointsSemantics(String points);

  /// No description provided for @examPenaltyIncorrect.
  ///
  /// In es, this message translates to:
  /// **'Cada fallo resta {incorrectPoints}. En blanco no resta.'**
  String examPenaltyIncorrect(String incorrectPoints);

  /// No description provided for @examPenaltyUnanswered.
  ///
  /// In es, this message translates to:
  /// **'Cada pregunta en blanco resta {unansweredPoints}. Los fallos no restan.'**
  String examPenaltyUnanswered(String unansweredPoints);

  /// No description provided for @examPenaltyBoth.
  ///
  /// In es, this message translates to:
  /// **'Cada fallo resta {incorrectPoints} y cada pregunta en blanco, {unansweredPoints}.'**
  String examPenaltyBoth(String incorrectPoints, String unansweredPoints);

  /// No description provided for @examScoreCorrectCount.
  ///
  /// In es, this message translates to:
  /// **'Aciertos'**
  String get examScoreCorrectCount;

  /// No description provided for @examScoreIncorrectCount.
  ///
  /// In es, this message translates to:
  /// **'Fallos'**
  String get examScoreIncorrectCount;

  /// No description provided for @examScoreUnansweredCount.
  ///
  /// In es, this message translates to:
  /// **'En blanco'**
  String get examScoreUnansweredCount;

  /// No description provided for @examResultSettingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes del simulacro'**
  String get examResultSettingsTitle;

  /// No description provided for @examResultSettingsOpen.
  ///
  /// In es, this message translates to:
  /// **'Ajustes de este simulacro'**
  String get examResultSettingsOpen;

  /// No description provided for @examResultSettingsPresetNote.
  ///
  /// In es, this message translates to:
  /// **'Así estaba la plantilla cuando hiciste este simulacro, el {date} a las {time}. Si la cambias, esto no cambia.'**
  String examResultSettingsPresetNote(String date, String time);

  /// No description provided for @examResultSettingsOfficialNote.
  ///
  /// In es, this message translates to:
  /// **'Así era el examen oficial cuando hiciste este simulacro, el {date} a las {time}.'**
  String examResultSettingsOfficialNote(String date, String time);

  /// No description provided for @examSettingsFeedbackImmediate.
  ///
  /// In es, this message translates to:
  /// **'En cada pregunta'**
  String get examSettingsFeedbackImmediate;

  /// No description provided for @examSettingsFeedbackEndOfExam.
  ///
  /// In es, this message translates to:
  /// **'Al final'**
  String get examSettingsFeedbackEndOfExam;

  /// No description provided for @examResultSettingsFeedbackImmediateDescription.
  ///
  /// In es, this message translates to:
  /// **'Viste si acertabas al responder cada pregunta.'**
  String get examResultSettingsFeedbackImmediateDescription;

  /// No description provided for @examResultSettingsFeedbackEndOfExamDescription.
  ///
  /// In es, this message translates to:
  /// **'Viste los aciertos al terminar, como en el examen.'**
  String get examResultSettingsFeedbackEndOfExamDescription;

  /// No description provided for @examSettingsTermDefinitionsAvailable.
  ///
  /// In es, this message translates to:
  /// **'Con definiciones'**
  String get examSettingsTermDefinitionsAvailable;

  /// No description provided for @examSettingsTermDefinitionsHidden.
  ///
  /// In es, this message translates to:
  /// **'Sin definiciones'**
  String get examSettingsTermDefinitionsHidden;

  /// No description provided for @examResultSettingsTermDefinitionsAvailableDescription.
  ///
  /// In es, this message translates to:
  /// **'Podías tocar los términos subrayados para leer su definición.'**
  String get examResultSettingsTermDefinitionsAvailableDescription;

  /// No description provided for @examResultSettingsTermDefinitionsHiddenDescription.
  ///
  /// In es, this message translates to:
  /// **'Los enunciados no mostraban definiciones, como en el examen.'**
  String get examResultSettingsTermDefinitionsHiddenDescription;

  /// No description provided for @examResultSettingsDrawBalancedDescription.
  ///
  /// In es, this message translates to:
  /// **'Al azar y repartidas por temas, como en el examen.'**
  String get examResultSettingsDrawBalancedDescription;

  /// No description provided for @examResultSettingsDrawUnansweredFirstDescription.
  ///
  /// In es, this message translates to:
  /// **'Primero las que aún no habías respondido.'**
  String get examResultSettingsDrawUnansweredFirstDescription;

  /// No description provided for @examResultSettingsDrawMistakesFirstDescription.
  ///
  /// In es, this message translates to:
  /// **'Primero las que habías fallado y aún no habías vuelto a acertar.'**
  String get examResultSettingsDrawMistakesFirstDescription;

  /// No description provided for @examResultSettingsSearch.
  ///
  /// In es, this message translates to:
  /// **'Solo entre las preguntas de tu búsqueda «{searchText}».'**
  String examResultSettingsSearch(String searchText);

  /// No description provided for @examSettingsScoringTitle.
  ///
  /// In es, this message translates to:
  /// **'Puntuación'**
  String get examSettingsScoringTitle;

  /// No description provided for @examSettingsScoringCorrect.
  ///
  /// In es, this message translates to:
  /// **'Acierto'**
  String get examSettingsScoringCorrect;

  /// No description provided for @examSettingsScoringIncorrect.
  ///
  /// In es, this message translates to:
  /// **'Fallo'**
  String get examSettingsScoringIncorrect;

  /// No description provided for @examSettingsScoringUnanswered.
  ///
  /// In es, this message translates to:
  /// **'En blanco'**
  String get examSettingsScoringUnanswered;

  /// Title of the Premium sheet, whatever feature the user tried.
  ///
  /// In es, this message translates to:
  /// **'Aprende sin límites'**
  String get premiumSheetTitle;

  /// Under the title of the Premium sheet. Premium lasts a year from the purchase.
  ///
  /// In es, this message translates to:
  /// **'Un año entero para preparar el examen, con todo desbloqueado.'**
  String get premiumSheetBody;

  /// The tag in a corner of the Premium sheet: how long Premium lasts. Shown in capitals.
  ///
  /// In es, this message translates to:
  /// **'1 año'**
  String get premiumSheetDuration;

  /// A line of the Premium sheet's breakdown, next to the price.
  ///
  /// In es, this message translates to:
  /// **'Pagas hoy'**
  String get premiumSheetPaidToday;

  /// A line of the Premium sheet's breakdown, next to the day Premium would end if bought today, such as 14 dic 2027.
  ///
  /// In es, this message translates to:
  /// **'Premium hasta'**
  String get premiumSheetEndsOn;

  /// A line of the Premium sheet's breakdown: whether Premium renews by itself.
  ///
  /// In es, this message translates to:
  /// **'Renovación'**
  String get premiumSheetRenewal;

  /// Next to Renovación in the Premium sheet's breakdown: Premium never renews by itself.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get premiumSheetRenewalNone;

  /// A line of what Premium includes, in the Premium sheet.
  ///
  /// In es, this message translates to:
  /// **'Exámenes oficiales ilimitados'**
  String get premiumBenefitOfficialExam;

  /// A line of what Premium includes, in the Premium sheet.
  ///
  /// In es, this message translates to:
  /// **'Simulacros ilimitados'**
  String get premiumBenefitSimulacro;

  /// A line of what Premium includes, in the Premium sheet.
  ///
  /// In es, this message translates to:
  /// **'Tus propias plantillas de simulacro'**
  String get premiumBenefitCustomPreset;

  /// A line of what Premium includes, in the Premium sheet.
  ///
  /// In es, this message translates to:
  /// **'Todos los resultados al buscar'**
  String get premiumBenefitFullSearch;

  /// The Premium sheet's buy button. The price is the store's, already formatted, such as 9,99 €.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear un año por {price}'**
  String premiumSheetBuy(String price);

  /// The Premium sheet's buy button while the price is unknown.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear'**
  String get premiumSheetBuyWithoutPrice;

  /// Under the buy button of the Premium sheet: Premium is paid once and does not renew.
  ///
  /// In es, this message translates to:
  /// **'Un solo pago, nada que renovar, nada que cancelar.'**
  String get premiumSheetOneTimePayment;

  /// In the Premium sheet when this platform's store doesn't sell Premium, such as on the web.
  ///
  /// In es, this message translates to:
  /// **'Premium no se puede comprar en esta versión de la app.'**
  String get premiumSheetNotForSale;

  /// In the Premium sheet when the store can't be reached, to ask for the price or to buy.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido conectar con la tienda.'**
  String get premiumSheetStoreUnavailable;

  /// In the Premium sheet when the store took the order and the payment finishes later.
  ///
  /// In es, this message translates to:
  /// **'Tu pago está pendiente. Premium se activará en cuanto se complete.'**
  String get premiumSheetPending;

  /// In the Premium sheet when this device or account may not pay.
  ///
  /// In es, this message translates to:
  /// **'Esta cuenta no puede hacer compras. Revisa los controles parentales de la tienda.'**
  String get premiumSheetPaymentNotAllowed;

  /// In the Premium sheet when buying failed for any other reason.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido completar la compra. Inténtalo de nuevo.'**
  String get premiumSheetPurchaseFailed;

  /// In Ajustes, how long is left of the user's Premium, in whole days.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =0{Tu Premium termina hoy} =1{Te queda 1 día de Premium} other{Te quedan {days} días de Premium}}'**
  String premiumStatusDaysLeft(int days);

  /// In Ajustes, under how long is left of Premium: the day it ends, already formatted, such as 14 dic 2027.
  ///
  /// In es, this message translates to:
  /// **'Hasta el {date}.'**
  String premiumStatusEndsOn(String date);

  /// In Ajustes, when the user's Premium never ends.
  ///
  /// In es, this message translates to:
  /// **'Tienes Premium'**
  String get premiumStatusActive;

  /// In Ajustes, under Tienes Premium, when Premium never ends.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha de fin.'**
  String get premiumStatusNoEnd;

  /// In Ajustes, once the user's Premium has ended.
  ///
  /// In es, this message translates to:
  /// **'Tu Premium ha terminado'**
  String get premiumStatusEnded;

  /// In Ajustes, under Tu Premium ha terminado: the day it ended, already formatted, such as 14 dic 2027.
  ///
  /// In es, this message translates to:
  /// **'Terminó el {date}.'**
  String premiumStatusEndedOn(String date);

  /// Title of the screen that celebrates buying Premium.
  ///
  /// In es, this message translates to:
  /// **'¡Ya eres Premium!'**
  String get premiumWelcomeTitle;

  /// Under the title of the screen that celebrates buying Premium.
  ///
  /// In es, this message translates to:
  /// **'Todo desbloqueado, sin límites, hasta el día del examen.'**
  String get premiumWelcomeBody;

  /// Tooltip of the button that closes the screen that celebrates buying Premium.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get premiumWelcomeClose;

  /// Button of the screen that celebrates buying Premium, when the user bought it to start an official exam.
  ///
  /// In es, this message translates to:
  /// **'Empezar examen oficial'**
  String get premiumWelcomeContinueOfficialExam;

  /// Button of the screen that celebrates buying Premium, when the user bought it to start a simulacro.
  ///
  /// In es, this message translates to:
  /// **'Empezar simulacro'**
  String get premiumWelcomeContinueSimulacro;

  /// Button of the screen that celebrates buying Premium, when the user bought it to create a simulacro preset.
  ///
  /// In es, this message translates to:
  /// **'Crear plantilla'**
  String get premiumWelcomeContinueCustomPreset;

  /// Button of the screen that celebrates buying Premium, when the user bought it to see every result of a search.
  ///
  /// In es, this message translates to:
  /// **'Ver todos los resultados'**
  String get premiumWelcomeContinueFullSearch;

  /// Settings developer option and title of the page that shows what each feature allows and how much the user used of it.
  ///
  /// In es, this message translates to:
  /// **'Límites'**
  String get featureLimits;

  /// Under the settings option that opens the limits page.
  ///
  /// In es, this message translates to:
  /// **'Lo que permite cada función y lo que llevas usado'**
  String get featureLimitsSubtitle;

  /// On the limits page when they fail to load.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar los límites.'**
  String get featureLimitsLoadFailure;

  /// On the limits page, the feature of starting the official exam.
  ///
  /// In es, this message translates to:
  /// **'Exámenes oficiales'**
  String get featureLimitOfficialExam;

  /// On the limits page, the feature of starting a simulacro.
  ///
  /// In es, this message translates to:
  /// **'Simulacros'**
  String get featureLimitSimulacro;

  /// On the limits page, the feature of creating a simulacro preset of one's own.
  ///
  /// In es, this message translates to:
  /// **'Plantillas propias'**
  String get featureLimitCustomPreset;

  /// On the limits page, the feature of seeing every result of a question search.
  ///
  /// In es, this message translates to:
  /// **'Todos los resultados al buscar'**
  String get featureLimitFullSearch;

  /// On the limits page, for a feature without limit.
  ///
  /// In es, this message translates to:
  /// **'Ilimitado'**
  String get featureLimitUnlimited;

  /// On the limits page, for a feature the user may not use.
  ///
  /// In es, this message translates to:
  /// **'No disponible'**
  String get featureLimitLocked;

  /// On the limits page, for a list of which the user sees only the first items.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Solo el primer resultado} other{Solo los {count} primeros resultados}}'**
  String featureLimitPreview(int count);

  /// On the limits page, how many of the uses a feature allows count now.
  ///
  /// In es, this message translates to:
  /// **'Usados: {used} de {limit}'**
  String featureLimitUses(int used, int limit);

  /// On the limits page, after the uses of a feature whose uses count forever.
  ///
  /// In es, this message translates to:
  /// **'No se renueva'**
  String get featureLimitForLife;

  /// On the limits page, after the uses of a feature whose uses count for a period, while none counts. The duration is featureLimitDays or featureLimitHours.
  ///
  /// In es, this message translates to:
  /// **'Cada uso cuenta durante {duration}'**
  String featureLimitWindow(String duration);

  /// On the limits page, when the oldest use that counts stops counting. The date is formatted, with the time.
  ///
  /// In es, this message translates to:
  /// **'Recuperas un uso el {date}'**
  String featureLimitRenewsAt(String date);

  /// On the limits page, for a feature open for a period from the first use. The duration is featureLimitDays or featureLimitHours.
  ///
  /// In es, this message translates to:
  /// **'Prueba de {duration}'**
  String featureLimitTrial(String duration);

  /// On the limits page, after a trial that has not started.
  ///
  /// In es, this message translates to:
  /// **'Empieza con el primer uso'**
  String get featureLimitTrialNotStarted;

  /// On the limits page, when a trial in progress ends. The date is formatted, with the time.
  ///
  /// In es, this message translates to:
  /// **'Termina el {date}'**
  String featureLimitTrialEndsAt(String date);

  /// On the limits page, when a trial ended. The date is formatted, with the time.
  ///
  /// In es, this message translates to:
  /// **'Terminó el {date}'**
  String featureLimitTrialEnded(String date);

  /// A period on the limits page, in days.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 día} other{{count} días}}'**
  String featureLimitDays(int count);

  /// A period on the limits page, in hours.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 hora} other{{count} horas}}'**
  String featureLimitHours(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
