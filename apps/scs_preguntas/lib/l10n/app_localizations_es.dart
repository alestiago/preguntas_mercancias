// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class ScsLocalizationsEs extends ScsLocalizations {
  ScsLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Preguntas SCS Enfermería';

  @override
  String get questionCredits =>
      'Repertorio definitivo de preguntas de Enfermería del Servicio Canario de la Salud (Gobierno de Canarias), certificado el 30/11/2023. Esta app no es oficial ni está vinculada al Servicio Canario de la Salud.';

  @override
  String get onboardingQuestionsTitle => 'Aumenta tus opciones de aprobar';

  @override
  String get onboardingQuestionsBody =>
      'Prepara el examen de Enfermería con las 500+ preguntas oficiales del **Servicio Canario de la Salud**.';

  @override
  String get onboardingNoAdsTitle => 'Sin anuncios';

  @override
  String get onboardingNoAdsBody =>
      'Nada interrumpe tu estudio. Sin registro y sin conexión: tus datos se quedan en tu móvil.';

  @override
  String get onboardingExamTitle => 'Llega al examen con confianza';

  @override
  String onboardingExamBody(int questionCount) {
    return 'Haz simulacros de $questionCount preguntas al azar y mira cómo sube tu nota.';
  }

  @override
  String get studyTipReadTheEndingTitle =>
      'Lee el final: 1 de cada 3 pide la incorrecta';

  @override
  String get studyTipReadTheEndingBody =>
      'Muchas preguntas terminan con «señale la opción **INCORRECTA**» o «**excepto**». Léelo antes que las opciones: en esas preguntas, la respuesta es la afirmación falsa.';

  @override
  String get studyTipReadTheEndingEvidence =>
      '196 de las 540 preguntas oficiales, un 36 %.';

  @override
  String get studyTipAllCorrectOptionTitle =>
      '«Todas son correctas» suele ser la buena';

  @override
  String get studyTipAllCorrectOptionBody =>
      'Cuando aparece entre las opciones, es la respuesta correcta **4 de cada 5 veces**. Si dudas entre ella y otra, apuesta por ella.';

  @override
  String get studyTipAllCorrectOptionEvidence =>
      'Correcta en el 81 % de las 58 preguntas oficiales que la tienen.';

  @override
  String get studyTipLongestAnswerTitle =>
      'La respuesta más larga suele ser la buena';

  @override
  String get studyTipLongestAnswerBody =>
      'Cuando la pregunta pide la opción correcta, la más larga acierta **casi la mitad de las veces**. Si es claramente la más larga, **6 de cada 10**.';

  @override
  String get studyTipLongestAnswerEvidence =>
      'Correcta en el 48 % de 130 preguntas, y en el 59 % de 87 cuando es al menos un 30 % más larga que la siguiente.';

  @override
  String get studyTipShortestAnswerTitle => 'Descarta la respuesta más corta';

  @override
  String get studyTipShortestAnswerBody =>
      'Cuando la pregunta pide la opción correcta, la más corta solo acierta **1 de cada 7 veces**.';

  @override
  String get studyTipShortestAnswerEvidence =>
      'Correcta en el 13 % de 104 preguntas, frente al 25 % por azar.';

  @override
  String get studyTipFrequentTopicsTitle => 'Los temas que más se repiten';

  @override
  String get studyTipFrequentTopicsBody =>
      '- **Vacunas**: 18 preguntas.\n- **Continuidad de cuidados**: 13.\n- **Violencia de género** (Ley Orgánica 1/2004): 12.\n- **Plan de Calidad del SNS**: 11.\n- **Sondajes**: 10.';

  @override
  String get studyTipFrequentTopicsEvidence =>
      'Preguntas que mencionan cada tema, de las 540 oficiales.';

  @override
  String get studyTipNursingModelsTitle => 'Los modelos enfermeros pesan poco';

  @override
  String get studyTipNursingModelsBody =>
      '**Marjory Gordon** aparece en 5 preguntas, la **NANDA** y **Virginia Henderson** en 3 y **Dorothea Orem** en 2. Repásalos, pero no les dediques más tiempo que a las vacunas.';

  @override
  String get studyTipNursingModelsEvidence => 'De las 540 preguntas oficiales.';

  @override
  String get studyTipAnswerLetterTitle => 'La D no acierta más por ser la D';

  @override
  String get studyTipAnswerLetterBody =>
      'La **D** es la correcta algo más a menudo, pero solo porque ahí suele estar «Todas son correctas». Sin esa opción, **ninguna letra destaca**.';

  @override
  String get studyTipAnswerLetterEvidence =>
      'Sin «todas» ni «ninguna», la D es la correcta en el 22 % de 454 preguntas.';

  @override
  String get studyTipAbsoluteWordsTitle =>
      '«Siempre» y «todos» no son siempre falsos';

  @override
  String get studyTipAbsoluteWordsBody =>
      'En este banco, las respuestas con palabras absolutas **no fallan más** que las demás. No las descartes solo por eso.';

  @override
  String get studyTipAbsoluteWordsEvidence =>
      'Correctas el 37 % de 76 respuestas, frente al 25 % por azar.';

  @override
  String get studyTipHedgeWordsTitle => '«Puede» no delata la correcta';

  @override
  String get studyTipHedgeWordsBody =>
      'Se dice que las respuestas matizadas suelen ser ciertas. Aquí **no aciertan más** que las demás.';

  @override
  String get studyTipHedgeWordsEvidence =>
      'Correctas el 21 % de 62 respuestas, frente al 25 % por azar.';
}
