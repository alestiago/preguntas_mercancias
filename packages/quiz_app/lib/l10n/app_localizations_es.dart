// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get allSections => 'Todas';

  @override
  String get sectionSelectionHeading => '¿Qué quieres practicar?';

  @override
  String get sectionSelectionAllTitle => 'Todas las materias';

  @override
  String get sectionSelectionAllSubtitle => 'Preguntas de todo el temario';

  @override
  String get sectionSelectionListTitle => 'Por materia';

  @override
  String sectionSelectionCorrectOfTotal(int correct, int total) {
    return '$correct de $total correctas';
  }

  @override
  String get homeProgressTitle => 'Tu progreso';

  @override
  String homeCorrectOfTotal(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'correctas',
      one: 'correcta',
    );
    return '$_temp0 de $total';
  }

  @override
  String get homePracticeSectionTitle => 'Practicar';

  @override
  String get homeReviewSubtitle => 'Vuelven hasta que las aciertes';

  @override
  String get homePendingSubtitle => 'Las que aún no has respondido';

  @override
  String get homeSimulacroSubtitle => 'Preguntas como en el examen';

  @override
  String get answerHistoryTitle => 'Historial';

  @override
  String get answerHistoryEmpty =>
      'Todavía no has respondido ninguna pregunta.';

  @override
  String get answerHistoryLoadFailure => 'No se pudo cargar el historial.';

  @override
  String get answerHistoryLoadMore => 'Cargar más';

  @override
  String answerHistorySelection(String answerText) {
    return 'Elegida: $answerText';
  }

  @override
  String get answerHistoryUnknownQuestion => 'Pregunta no disponible';

  @override
  String get answerHistoryOnlyIncorrect => 'Solo falladas';

  @override
  String get answerHistoryNoIncorrect =>
      'No hay respuestas falladas entre las cargadas.';

  @override
  String get answerHistorySearchHint => 'Palabras, norma o código';

  @override
  String get answerHistorySearchLabel => 'Buscar en tus respuestas';

  @override
  String get answerHistorySearchClear => 'Borrar la búsqueda';

  @override
  String get answerHistorySearchFailure => 'No se pudo completar la búsqueda.';

  @override
  String answerHistorySearchNoResults(String query) {
    return 'Ninguna de tus respuestas coincide con «$query».';
  }

  @override
  String answerHistorySearchNoIncorrect(String query) {
    return 'Ninguna respuesta fallada de las cargadas coincide con «$query».';
  }

  @override
  String answerHistoryExamGroupTitle(String score) {
    return 'Simulacro · $score';
  }

  @override
  String answerHistoryExamGroupAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respuestas',
      one: '1 respuesta',
    );
    return '$_temp0';
  }

  @override
  String get historyExamsTab => 'Simulacros';

  @override
  String get historyAnswersTab => 'Respuestas';

  @override
  String get examHistoryEmpty =>
      'Aún no has terminado ningún simulacro. Los que termines a partir de ahora aparecerán aquí.';

  @override
  String get examHistoryStartExam => 'Hacer un simulacro';

  @override
  String get examHistoryLoadFailure =>
      'No se pudo cargar el historial de simulacros.';

  @override
  String get examResultLoadFailure => 'No se pudo cargar el simulacro.';

  @override
  String get examScoreTrendTitle => 'Evolución de la nota';

  @override
  String examScoreTrendSemantics(int count, String scores) {
    return 'Evolución de la nota en los últimos $count simulacros, del más antiguo al más reciente: $scores.';
  }

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get accountSectionTitle => 'Cuenta';

  @override
  String get accountDevices => 'Dispositivos';

  @override
  String get accountOpenSessions => 'Sesiones abiertas';

  @override
  String accountDevicesFull(int limit) {
    return 'Puedes usar tu cuenta en $limit dispositivos a la vez. Para entrar en otro, cierra sesión en uno de ellos.';
  }

  @override
  String accountDeviceLimit(int limit) {
    return 'Puedes usar tu cuenta en $limit dispositivos a la vez.';
  }

  @override
  String accountSlotCount(int limit) {
    return 'de $limit';
  }

  @override
  String get accountCurrentDevice => 'Este';

  @override
  String accountSessionStarted(String date) {
    return 'Sesión iniciada el $date';
  }

  @override
  String get accountEmptySlot => 'Hueco libre';

  @override
  String get accountEmptySlotHint => 'Entra con tu cuenta en otro dispositivo.';

  @override
  String get accountCloseOthers => 'Cerrar sesión en los demás';

  @override
  String accountChangesLeft(int limit, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'Te quedan $remaining.',
      one: 'Te queda 1.',
      zero: 'No te quedan cambios.',
    );
    return 'Puedes cambiar de dispositivo $limit veces al mes. $_temp0';
  }

  @override
  String accountPremiumExpiry(String date) {
    return 'Hasta el $date · No se renueva solo';
  }

  @override
  String get accountPremiumYear => 'Premium · 1 año';

  @override
  String accountPaidAt(String date, String store) {
    return 'Pagado el $date en $store';
  }

  @override
  String get accountRestore => 'Restaurar compras';

  @override
  String get accountAccessMethod => 'Método de acceso';

  @override
  String get accountEmailMethod => 'Correo electrónico';

  @override
  String get accountGoogleMethod => 'Google';

  @override
  String get accountLocalSignOut => 'Cerrar sesión en este dispositivo';

  @override
  String get accountLocalSignOutHint =>
      'Tu Premium sigue vinculado a tu cuenta.';

  @override
  String get accountDelete => 'Eliminar cuenta';

  @override
  String get accountDeleteHint =>
      'Elimina tu cuenta y desvincula tus dispositivos.';

  @override
  String get accountConfirmDelete => '¿Eliminar tu cuenta?';

  @override
  String get accountConfirmSignOut => '¿Cerrar sesión en este dispositivo?';

  @override
  String get guestAccount => 'Invitado';

  @override
  String get anonymousSession => 'Sesión anónima';

  @override
  String get signedInAccount => 'Sesión iniciada';

  @override
  String get accountLoadFailure => 'No se pudo acceder a tu cuenta.';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get signingOut => 'Cerrando sesión…';

  @override
  String get signOutFailure =>
      'No se pudo cerrar la sesión. Inténtalo de nuevo.';

  @override
  String get studySectionTitle => 'Estudio';

  @override
  String get informationSectionTitle => 'Información';

  @override
  String get developerOptionsTitle => 'Opciones de desarrollador';

  @override
  String get appVersion => 'Versión';

  @override
  String get questionCredits => 'Fuente de las preguntas';

  @override
  String get shuffleAnswersTitle => 'Aleatorización inteligente de respuestas';

  @override
  String get shuffleAnswersSubtitle =>
      'Mezcla el orden de las respuestas, si la pregunta lo permite, para que no las memorices por su posición.';

  @override
  String get resetProgress => 'Reiniciar progreso';

  @override
  String get resetProgressSubtitle =>
      'Borra tus respuestas, estadísticas y simulacros.';

  @override
  String get resetProgressConfirmationTitle => 'Reiniciar progreso';

  @override
  String get resetProgressConfirmationMessage =>
      'Se borrarán tus respuestas, estadísticas y simulacros. Esta acción no se puede deshacer.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get progressReset => 'Progreso reiniciado';

  @override
  String get progressResetFailure => 'No se pudo reiniciar el progreso.';

  @override
  String get startSimulacro => 'Simulacro';

  @override
  String get correctQuestions => 'Correctas';

  @override
  String get questionsToReview => 'Por repasar';

  @override
  String get reviewPracticeTitle => 'Por repasar';

  @override
  String get pendingQuestions => 'Pendientes';

  @override
  String get homeLoadFailure => 'No se pudo cargar el progreso.';

  @override
  String get practiceLoadFailure => 'No se pudieron cargar las preguntas.';

  @override
  String get retry => 'Reintentar';

  @override
  String questionProgress(int currentQuestionNumber, int questionCount) {
    return 'Pregunta $currentQuestionNumber de $questionCount';
  }

  @override
  String questionProgressStatus(
    int currentQuestionNumber,
    int questionCount,
    String status,
  ) {
    return 'Pregunta $currentQuestionNumber de $questionCount: $status';
  }

  @override
  String get questionNavigationTitle => 'Preguntas';

  @override
  String get questionNavigationOpen => 'Ver preguntas';

  @override
  String questionNavigationQuestion(int questionNumber) {
    return 'Pregunta $questionNumber';
  }

  @override
  String get exitSimulacro => 'Salir';

  @override
  String get correctAnswerFeedbackTitle => 'Correcta';

  @override
  String get incorrectAnswerFeedbackTitle => 'Incorrecta';

  @override
  String incorrectAnswerVerdict(String optionCode) {
    return 'Incorrecta · Era la $optionCode';
  }

  @override
  String answerOptionSemantics(String optionCode, String answerText) {
    return 'Opción $optionCode: $answerText';
  }

  @override
  String get selectedAnswerSemantics => 'Elegida';

  @override
  String correctAnswer(String optionCode, String answerText) {
    return 'Respuesta correcta: $optionCode. $answerText';
  }

  @override
  String questionReference(String reference) {
    return 'Norma: $reference';
  }

  @override
  String get nextQuestion => 'Siguiente';

  @override
  String get previousQuestion => 'Anterior';

  @override
  String get restartPractice => 'Reiniciar';

  @override
  String get finishPractice => 'Finalizar';

  @override
  String scorePill(
    int correctCount,
    int answeredQuestionCount,
    int scorePercentage,
  ) {
    return '$correctCount/$answeredQuestionCount ($scorePercentage%)';
  }

  @override
  String scorePillCompact(int correctCount, int answeredQuestionCount) {
    return '$correctCount/$answeredQuestionCount';
  }

  @override
  String scoreSemantics(
    int correctCount,
    int answeredQuestionCount,
    int scorePercentage,
  ) {
    return 'Puntuación: $correctCount correctas de $answeredQuestionCount respondidas, $scorePercentage%.';
  }

  @override
  String elapsedTimeSemantics(String duration) {
    return 'Tiempo transcurrido: $duration';
  }

  @override
  String homeProgressSemantics(
    int correctCount,
    int incorrectCount,
    int unansweredCount,
  ) {
    return 'Progreso: $correctCount correctas, $incorrectCount por repasar y $unansweredCount pendientes.';
  }

  @override
  String get noQuestionsAvailable => 'No hay preguntas disponibles.';

  @override
  String get practiceSummaryTitle => 'Resultado del simulacro';

  @override
  String practiceSummaryElapsedTime(String duration) {
    return 'Tiempo empleado: $duration';
  }

  @override
  String get practiceSummaryQuestionsTitle => 'Detalle de respuestas';

  @override
  String get practiceSummaryUnanswered => 'Sin responder';

  @override
  String practiceSummaryCorrectAnswer(String answerText) {
    return 'Correcta: $answerText';
  }

  @override
  String get answeredQuestionStatus => 'Respondida';

  @override
  String get backToHome => 'Volver al inicio';

  @override
  String get backToAnswerHistory => 'Volver al historial';

  @override
  String get mistakeReviewTitle => 'Repasar falladas';

  @override
  String get practiceSummaryReviewMistakes => 'Repasar falladas';

  @override
  String get practiceSummaryRetakeExam => 'Repetir simulacro';

  @override
  String get examResultSaveFailure =>
      'No se pudo guardar el simulacro en el historial.';

  @override
  String get replayOnboarding => 'Ver introducción';

  @override
  String get replayOnboardingSubtitle => 'Solo visible en modo depuración.';

  @override
  String get entitlementOverrideTitle => 'Probar como';

  @override
  String get entitlementOverrideSubtitle =>
      'Cambia lo que la app cree que has comprado, para probar las funciones de pago. Solo en modo depuración.';

  @override
  String get entitlementOverrideReal => 'Real';

  @override
  String get entitlementOverrideNone => 'Gratis';

  @override
  String get entitlementPremium => 'Premium';

  @override
  String get onboardingSkip => 'Saltar';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingStart => 'Empezar a practicar';

  @override
  String get onboardingAnswerShuffleTitle => '¿Mezclamos las respuestas?';

  @override
  String get onboardingAnswerShuffleBody =>
      'Así aprendes la respuesta, no su posición. Puedes cambiarlo en Ajustes.';

  @override
  String get onboardingAnswerShuffleSwitch => 'Mezclar las respuestas';

  @override
  String get onboardingAnswerShuffleRecommended => 'Recomendado';

  @override
  String onboardingPageIndicatorSemantics(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String get questionSearchTitle => 'Buscar preguntas';

  @override
  String get questionSearchFieldHint => 'Palabras, norma o código';

  @override
  String get questionSearchClear => 'Borrar la búsqueda';

  @override
  String get questionSearchPreparing => 'Preparando la búsqueda…';

  @override
  String get questionSearchPreparationFailure =>
      'No se pudo preparar la búsqueda.';

  @override
  String get questionSearchIdle =>
      'Busca por palabras del enunciado o de las respuestas, por norma (por ejemplo, Ley 16/1987) o por código de pregunta.';

  @override
  String questionSearchNoResults(String query) {
    return 'Ninguna pregunta contiene «$query».';
  }

  @override
  String get questionSearchFailure => 'No se pudo completar la búsqueda.';

  @override
  String get questionSearchLoadMore => 'Cargar más';

  @override
  String get backToSearch => 'Volver a la búsqueda';

  @override
  String get officialExamName => 'Examen oficial';

  @override
  String get officialExamLocked => 'Como en el examen. No se puede modificar.';

  @override
  String simulacroSetupFreeUsesLeft(int remaining, int limit, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other:
          'Te quedan **$remaining de $limit** simulacros gratis de **$name**',
      one: 'Te queda **1 de $limit** simulacros gratis de **$name**',
    );
    return '$_temp0';
  }

  @override
  String simulacroSetupFreeUsesSpent(int limit, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: 'Has hecho tus **$limit** simulacros gratis de **$name**',
      one: 'Has hecho tu simulacro gratis de **$name**',
    );
    return '$_temp0';
  }

  @override
  String examQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas',
      one: '1 pregunta',
    );
    return '$_temp0';
  }

  @override
  String get examFeedbackImmediateShort => 'corrección al momento';

  @override
  String get examFeedbackEndOfExamShort => 'corrección al final';

  @override
  String examSettingsSummary(String questionCount, String feedback) {
    return '$questionCount · $feedback';
  }

  @override
  String get simulacroSetupTitle => 'Nuevo simulacro';

  @override
  String get simulacroSetupStart => 'Empezar';

  @override
  String simulacroSetupSearchSummary(int count, String text) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas coinciden',
      one: '1 pregunta coincide',
    );
    return '$_temp0 con «$text».';
  }

  @override
  String get simulacroSetupAllMatches => 'Todas las coincidencias';

  @override
  String get simulacroSetupNotEnoughQuestions => 'No hay suficientes preguntas';

  @override
  String get simulacroSectionTitle => 'Simulacros';

  @override
  String get examPresetsTitle => 'Plantillas de simulacro';

  @override
  String get examPresetsSubtitle =>
      'Elige cuántas preguntas tiene cada simulacro, cuándo ves si aciertas, qué preguntas salen y cuánto puntúa cada respuesta.';

  @override
  String get examPresetsNew => 'Nueva plantilla';

  @override
  String get examPresetsRestoreDefaults => 'Restaurar predeterminadas';

  @override
  String get examPresetsRestoreConfirmationTitle =>
      '¿Restaurar las plantillas predeterminadas?';

  @override
  String get examPresetsRestoreConfirmationMessage =>
      'Las plantillas que vienen con la app vuelven a ser como eran. Las tuyas se quedan como están.';

  @override
  String get examPresetsRestore => 'Restaurar';

  @override
  String get examPresetsRestored => 'Plantillas restauradas.';

  @override
  String get examPresetsEmpty =>
      'No tienes plantillas. Crea una o restaura las predeterminadas.';

  @override
  String get examPresetsLoadFailure => 'No se pudieron cargar las plantillas.';

  @override
  String get examPresetsWriteFailure => 'No se pudo guardar el cambio.';

  @override
  String get examPresetEditorEditTitle => 'Editar plantilla';

  @override
  String get examPresetNameLabel => 'Nombre';

  @override
  String get examPresetQuestionCountLabel => 'Número de preguntas';

  @override
  String examPresetQuestionCountError(int max) {
    return 'Escribe un número del 1 al $max.';
  }

  @override
  String get examPresetSave => 'Guardar';

  @override
  String get examPresetNameOptionalLabel => 'Nombre (opcional)';

  @override
  String get examPresetQuestionsSection => 'Qué preguntas';

  @override
  String get examPresetDuringExamSection => 'Durante el simulacro';

  @override
  String get examPresetQuestionCountRowLabel => 'Cuántas';

  @override
  String get examPresetDrawRowLabel => 'Cuáles salen';

  @override
  String get examPresetFeedbackRowLabel => 'Ves si aciertas';

  @override
  String get examPresetTermDefinitionsTitle => 'Definiciones de términos';

  @override
  String get examPresetTermDefinitionsOn =>
      'Toca un término subrayado para ver qué significa.';

  @override
  String get examPresetTermDefinitionsOff =>
      'Los términos salen sin definiciones.';

  @override
  String get examPresetChanged => 'Cambiado';

  @override
  String get examPresetSheetDone => 'Listo';

  @override
  String get examPresetQuestionCountSheetTitle => 'Cuántas preguntas';

  @override
  String examPresetQuestionCountUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'preguntas',
      one: 'pregunta',
    );
    return '$_temp0';
  }

  @override
  String get examPresetQuestionCountDecrease => 'Menos preguntas';

  @override
  String get examPresetQuestionCountIncrease => 'Más preguntas';

  @override
  String examPresetOfficialQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'El examen oficial tiene $count.',
      one: 'El examen oficial tiene 1.',
    );
    return '$_temp0';
  }

  @override
  String get examPresetFeedbackSheetTitle => 'Cuándo ves si aciertas';

  @override
  String get examPresetFeedbackEndOfExamDescription =>
      'Como en el examen: ves qué acertaste al terminar.';

  @override
  String get examPresetFeedbackImmediateDescription =>
      'Ves la respuesta correcta nada más contestar. Bueno para estudiar.';

  @override
  String examPresetScoringPart(String points, String answer) {
    return '$points ($answer)';
  }

  @override
  String examPresetOfficialScoring(
    String correct,
    String incorrect,
    String unanswered,
  ) {
    return 'En el examen oficial: $correct, $incorrect y $unanswered.';
  }

  @override
  String get examPresetDrawBalancedTitle => 'De todo el temario';

  @override
  String get examPresetDrawBalancedDescription =>
      'Al azar y repartidas por temas, como en el examen.';

  @override
  String get examPresetDrawUnansweredFirstTitle => 'Las que no has hecho';

  @override
  String get examPresetDrawUnansweredFirstDescription =>
      'Primero las que nunca has respondido.';

  @override
  String get examPresetDrawMistakesFirstTitle => 'Las que fallaste';

  @override
  String get examPresetDrawMistakesFirstDescription =>
      'Primero las que fallaste y aún no has vuelto a acertar.';

  @override
  String get examPresetDrawFallback =>
      'Si no hay bastantes, se completa con otras.';

  @override
  String get examPresetSavePremium =>
      'Guardar tus propias plantillas es Premium.';

  @override
  String get examPresetSaveChangesPremium =>
      'Guardar cambios en las plantillas es Premium.';

  @override
  String get examPresetPointsDecrease => 'Menos';

  @override
  String get examPresetPointsIncrease => 'Más';

  @override
  String get examPresetDelete => 'Borrar plantilla';

  @override
  String get examPresetDeleteConfirm => 'Borrar';

  @override
  String examPresetDeleteConfirmationTitle(String name) {
    return '¿Borrar «$name»?';
  }

  @override
  String get examPresetDeleteConfirmationMessage =>
      'Los simulacros que ya hiciste con ella se quedan en el historial.';

  @override
  String get questionSearchStartSimulacro => 'Simulacro con estos resultados';

  @override
  String examHistorySearchOrigin(String text) {
    return 'Búsqueda: «$text»';
  }

  @override
  String get exitSimulacroDialogTitle => '¿Qué quieres hacer con el simulacro?';

  @override
  String get exitSimulacroDialogMessage =>
      'Si lo pausas, podrás continuarlo más tarde donde lo dejas. Si lo descartas, tus respuestas siguen contando para tu progreso, pero no se guardará en el historial.';

  @override
  String get exitSimulacroPause => 'Pausar y salir';

  @override
  String get exitSimulacroDiscard => 'Descartar intento';

  @override
  String get pendingSimulacroTitle => 'Simulacro sin terminar';

  @override
  String pendingSimulacroProgress(
    int answeredCount,
    int questionCount,
    String elapsedTime,
  ) {
    return '$answeredCount de $questionCount respondidas · $elapsedTime';
  }

  @override
  String get pendingSimulacroResume => 'Continuar';

  @override
  String get pendingSimulacroDiscard => 'Descartar';

  @override
  String get pendingSimulacroDiscardConfirmationTitle =>
      '¿Descartar el simulacro sin terminar?';

  @override
  String get pendingSimulacroDiscardConfirmationMessage =>
      'Tus respuestas siguen contando para tu progreso, pero el simulacro no se guardará en el historial.';

  @override
  String pendingSimulacroReplaceConfirmationMessage(
    int answeredCount,
    int questionCount,
  ) {
    return 'Tienes un simulacro a medias ($answeredCount de $questionCount respondidas). Si empiezas otro, se descartará.';
  }

  @override
  String get pendingSimulacroReplaceConfirm => 'Descartar y empezar';

  @override
  String get pendingSimulacroUnavailable =>
      'Las preguntas de ese simulacro ya no están en el banco, así que se ha descartado.';

  @override
  String get examHistoryInProgressTitle => 'En curso';

  @override
  String glossaryTermSemanticLabel(String words) {
    return '$words, ver definición';
  }

  @override
  String glossaryTermSource(String source) {
    return 'Fuente: $source';
  }

  @override
  String get glossarySectionTitle => 'Glosario';

  @override
  String get glossaryTermsTitle => 'Términos';

  @override
  String glossaryTermsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count términos con su definición',
      one: '1 término con su definición',
    );
    return '$_temp0';
  }

  @override
  String get glossaryTitle => 'Glosario';

  @override
  String get glossarySearchFieldHint => 'Buscar un término';

  @override
  String get glossarySearchClear => 'Borrar la búsqueda';

  @override
  String glossarySearchNoResults(String query) {
    return 'Ningún término contiene «$query».';
  }

  @override
  String get glossarySearchFailure => 'No se pudo completar la búsqueda.';

  @override
  String get glossarySearchLoadMore => 'Cargar más';

  @override
  String get glossaryMatchedAlias => 'También: ';

  @override
  String get studyTipKindTrick => 'Truco';

  @override
  String get studyTipKindMyth => 'Mito';

  @override
  String get studyTipKindFact => 'Dato';

  @override
  String get studyTipDismiss => 'Entendido';

  @override
  String examScoreMaxPoints(String maxPoints) {
    return 'de $maxPoints puntos';
  }

  @override
  String examScoreDetails(int scorePercentage, String duration) {
    return '$scorePercentage% · Tiempo empleado: $duration';
  }

  @override
  String examScoreResultPoints(
    String points,
    String maxPoints,
    int scorePercentage,
  ) {
    return '$points de $maxPoints puntos ($scorePercentage%)';
  }

  @override
  String examScoringCorrectShort(String points) {
    return 'acierto $points';
  }

  @override
  String examScoringIncorrectShort(String points) {
    return 'fallo $points';
  }

  @override
  String examScoringUnansweredShort(String points) {
    return 'en blanco $points';
  }

  @override
  String get examDrawUnansweredFirstShort => 'primero sin responder';

  @override
  String get examDrawMistakesFirstShort => 'primero tus fallos';

  @override
  String scorePillPoints(String points) {
    return '$points puntos';
  }

  @override
  String scorePointsSemantics(String points, int answeredCount) {
    String _temp0 = intl.Intl.pluralLogic(
      answeredCount,
      locale: localeName,
      other: '$answeredCount respuestas',
      one: '1 respuesta',
    );
    return '$points puntos en $_temp0';
  }

  @override
  String answerPointsSemantics(String points) {
    return '$points puntos';
  }

  @override
  String examPenaltyIncorrect(String incorrectPoints) {
    return 'Cada fallo resta $incorrectPoints. En blanco no resta.';
  }

  @override
  String examPenaltyUnanswered(String unansweredPoints) {
    return 'Cada pregunta en blanco resta $unansweredPoints. Los fallos no restan.';
  }

  @override
  String examPenaltyBoth(String incorrectPoints, String unansweredPoints) {
    return 'Cada fallo resta $incorrectPoints y cada pregunta en blanco, $unansweredPoints.';
  }

  @override
  String get examScoreCorrectCount => 'Aciertos';

  @override
  String get examScoreIncorrectCount => 'Fallos';

  @override
  String get examScoreUnansweredCount => 'En blanco';

  @override
  String get examResultSettingsTitle => 'Ajustes del simulacro';

  @override
  String get examResultSettingsOpen => 'Ajustes de este simulacro';

  @override
  String examResultSettingsPresetNote(String date, String time) {
    return 'Así estaba la plantilla cuando hiciste este simulacro, el $date a las $time. Si la cambias, esto no cambia.';
  }

  @override
  String examResultSettingsOfficialNote(String date, String time) {
    return 'Así era el examen oficial cuando hiciste este simulacro, el $date a las $time.';
  }

  @override
  String get examSettingsFeedbackImmediate => 'En cada pregunta';

  @override
  String get examSettingsFeedbackEndOfExam => 'Al final';

  @override
  String get examResultSettingsFeedbackImmediateDescription =>
      'Viste si acertabas al responder cada pregunta.';

  @override
  String get examResultSettingsFeedbackEndOfExamDescription =>
      'Viste los aciertos al terminar, como en el examen.';

  @override
  String get examSettingsTermDefinitionsAvailable => 'Con definiciones';

  @override
  String get examSettingsTermDefinitionsHidden => 'Sin definiciones';

  @override
  String get examResultSettingsTermDefinitionsAvailableDescription =>
      'Podías tocar los términos subrayados para leer su definición.';

  @override
  String get examResultSettingsTermDefinitionsHiddenDescription =>
      'Los enunciados no mostraban definiciones, como en el examen.';

  @override
  String get examResultSettingsDrawBalancedDescription =>
      'Al azar y repartidas por temas, como en el examen.';

  @override
  String get examResultSettingsDrawUnansweredFirstDescription =>
      'Primero las que aún no habías respondido.';

  @override
  String get examResultSettingsDrawMistakesFirstDescription =>
      'Primero las que habías fallado y aún no habías vuelto a acertar.';

  @override
  String examResultSettingsSearch(String searchText) {
    return 'Solo entre las preguntas de tu búsqueda «$searchText».';
  }

  @override
  String get examSettingsScoringTitle => 'Puntuación';

  @override
  String get examSettingsScoringCorrect => 'Acierto';

  @override
  String get examSettingsScoringIncorrect => 'Fallo';

  @override
  String get examSettingsScoringUnanswered => 'En blanco';

  @override
  String get premiumSheetTitle => 'Aprende sin límites';

  @override
  String get premiumSheetBody =>
      'Un año entero para preparar el examen, con todo desbloqueado.';

  @override
  String get premiumSheetDuration => '1 año';

  @override
  String get premiumSheetPaidToday => 'Pagas hoy';

  @override
  String get premiumSheetEndsOn => 'Premium hasta';

  @override
  String get premiumSheetRenewal => 'Renovación';

  @override
  String get premiumSheetRenewalNone => 'Ninguna';

  @override
  String get premiumBenefitOfficialExam => 'Exámenes oficiales ilimitados';

  @override
  String get premiumBenefitSimulacro => 'Simulacros ilimitados';

  @override
  String get premiumBenefitCustomPreset =>
      'Tus propias plantillas de simulacro';

  @override
  String get premiumBenefitFullSearch => 'Todos los resultados al buscar';

  @override
  String premiumSheetBuy(String price) {
    return 'Desbloquear un año por $price';
  }

  @override
  String get premiumSheetBuyWithoutPrice => 'Desbloquear';

  @override
  String get premiumSheetOneTimePayment =>
      'Un solo pago, nada que renovar, nada que cancelar.';

  @override
  String get premiumSheetNotForSale =>
      'Premium no se puede comprar en esta versión de la app.';

  @override
  String get premiumSheetStoreUnavailable =>
      'No se ha podido conectar con la tienda.';

  @override
  String get premiumSheetPending =>
      'Tu pago está pendiente. Premium se activará en cuanto se complete.';

  @override
  String get premiumSheetPaymentNotAllowed =>
      'Esta cuenta no puede hacer compras. Revisa los controles parentales de la tienda.';

  @override
  String get premiumSheetPurchaseFailed =>
      'No se ha podido completar la compra. Inténtalo de nuevo.';

  @override
  String premiumStatusDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Te quedan $days días de Premium',
      one: 'Te queda 1 día de Premium',
      zero: 'Tu Premium termina hoy',
    );
    return '$_temp0';
  }

  @override
  String premiumStatusEndsOn(String date) {
    return 'Hasta el $date.';
  }

  @override
  String get premiumStatusActive => 'Tienes Premium';

  @override
  String get premiumStatusNoEnd => 'Sin fecha de fin.';

  @override
  String get premiumStatusEnded => 'Tu Premium ha terminado';

  @override
  String premiumStatusEndedOn(String date) {
    return 'Terminó el $date.';
  }

  @override
  String get premiumWelcomeTitle => '¡Ya eres Premium!';

  @override
  String get premiumWelcomeBody =>
      'Todo desbloqueado, sin límites, hasta el día del examen.';

  @override
  String get premiumWelcomeClose => 'Cerrar';

  @override
  String get premiumWelcomeContinueOfficialExam => 'Empezar examen oficial';

  @override
  String get premiumWelcomeContinueSimulacro => 'Empezar simulacro';

  @override
  String get premiumWelcomeContinueCustomPreset => 'Crear plantilla';

  @override
  String get premiumWelcomeContinueFullSearch => 'Ver todos los resultados';

  @override
  String get featureLimits => 'Límites';

  @override
  String get featureLimitsSubtitle =>
      'Lo que permite cada función y lo que llevas usado';

  @override
  String get featureLimitsLoadFailure => 'No se han podido cargar los límites.';

  @override
  String get featureLimitOfficialExam => 'Exámenes oficiales';

  @override
  String get featureLimitSimulacro => 'Simulacros';

  @override
  String get featureLimitCustomPreset => 'Plantillas propias';

  @override
  String get featureLimitFullSearch => 'Todos los resultados al buscar';

  @override
  String get featureLimitUnlimited => 'Ilimitado';

  @override
  String get featureLimitLocked => 'No disponible';

  @override
  String featureLimitPreview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Solo los $count primeros resultados',
      one: 'Solo el primer resultado',
    );
    return '$_temp0';
  }

  @override
  String featureLimitUses(int used, int limit) {
    return 'Usados: $used de $limit';
  }

  @override
  String get featureLimitForLife => 'No se renueva';

  @override
  String featureLimitWindow(String duration) {
    return 'Cada uso cuenta durante $duration';
  }

  @override
  String featureLimitRenewsAt(String date) {
    return 'Recuperas un uso el $date';
  }

  @override
  String featureLimitTrial(String duration) {
    return 'Prueba de $duration';
  }

  @override
  String get featureLimitTrialNotStarted => 'Empieza con el primer uso';

  @override
  String featureLimitTrialEndsAt(String date) {
    return 'Termina el $date';
  }

  @override
  String featureLimitTrialEnded(String date) {
    return 'Terminó el $date';
  }

  @override
  String featureLimitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String featureLimitHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }
}
