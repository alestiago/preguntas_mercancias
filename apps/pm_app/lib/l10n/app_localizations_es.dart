// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class PmLocalizationsEs extends PmLocalizations {
  PmLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Preguntas Mercancias';

  @override
  String get onboardingQuestionsTitle => 'Aumenta tus opciones de aprobar';

  @override
  String get onboardingQuestionsBody =>
      'Prepara el examen de mercancías con las 4000+ preguntas oficiales del **Ministerio de Transportes**.';

  @override
  String get onboardingNoAdsTitle => 'Sin anuncios';

  @override
  String get onboardingNoAdsBody =>
      'Nada interrumpe tu estudio. Sin registro y sin conexión: tus datos se quedan en tu móvil.';

  @override
  String get onboardingExamTitle => 'Llega al examen con confianza';

  @override
  String onboardingExamBody(int questionCount) {
    return 'Haz simulacros de $questionCount preguntas como en el examen y mira cómo sube tu nota.';
  }

  @override
  String get studyTipAllCorrectOptionTitle =>
      '«Todas son correctas» suele ser la buena';

  @override
  String get studyTipAllCorrectOptionBody =>
      'Cuando aparece entre las opciones, es la respuesta correcta **casi 2 de cada 3 veces**. Si dudas entre ella y otra, apuesta por ella.';

  @override
  String get studyTipAllCorrectOptionEvidence =>
      'Correcta en el 64 % de las 401 preguntas oficiales que la tienen.';

  @override
  String get studyTipNoneCorrectOptionTitle =>
      'Desconfía de «Ninguna es correcta»';

  @override
  String get studyTipNoneCorrectOptionBody =>
      'Solo es la respuesta correcta **1 de cada 9 veces**. Antes de marcarla, asegúrate de que fallan de verdad las otras tres.';

  @override
  String get studyTipNoneCorrectOptionEvidence =>
      'Correcta en el 11 % de las 119 preguntas oficiales que la tienen.';

  @override
  String get studyTipCombinedOptionTitle =>
      '«A y B son correctas» acierta más de la mitad';

  @override
  String get studyTipCombinedOptionBody =>
      'Las opciones que juntan dos respuestas son la correcta **más de la mitad de las veces**. Si las dos que nombra te parecen ciertas, márcala.';

  @override
  String get studyTipCombinedOptionEvidence =>
      'Correcta en el 55 % de las 248 preguntas oficiales que la tienen.';

  @override
  String get studyTipAbsoluteWordsTitle => 'Cuidado con «solo» y «únicamente»';

  @override
  String get studyTipAbsoluteWordsBody =>
      'Las respuestas con **solo**, **únicamente**, **exclusivamente**, **siempre** o **nunca** rara vez son las correctas. Las normas suelen tener excepciones.';

  @override
  String get studyTipAbsoluteWordsEvidence =>
      '«Solo» está en la correcta en el 6 % de 770 respuestas y «siempre» en el 14 % de 490, frente al 25 % por azar.';

  @override
  String get studyTipLongestAnswerTitle =>
      'La respuesta más larga acierta algo más';

  @override
  String get studyTipLongestAnswerBody =>
      'Si no tienes ni idea, la opción más larga es la correcta **algo más a menudo**: 3 de cada 10 veces, frente a 1 de cada 4 por azar. Es una pista débil: úsala solo como último recurso.';

  @override
  String get studyTipLongestAnswerEvidence =>
      'Correcta en el 30 % de 2.648 preguntas, frente al 25 % por azar.';

  @override
  String get studyTipRecurringOptionsTitle =>
      'Las opciones que se repiten suelen ser trampa';

  @override
  String get studyTipRecurringOptionsBody =>
      'Algunas preguntas aparecen varias veces con opciones distintas. Si una opción ya te salió en otra versión de la misma pregunta, **probablemente sea incorrecta**. La que solo aparece una vez es la correcta mucho más a menudo.';

  @override
  String get studyTipRecurringOptionsEvidence =>
      'En 109 grupos de preguntas repetidas, las opciones que se repiten son correctas el 19 % de las veces y las que no, el 42 %.';

  @override
  String get studyTipTrapFiguresTitle => '50 %, 24 horas y 10 %: cifras trampa';

  @override
  String get studyTipTrapFiguresBody =>
      'Estas cifras aparecen en las respuestas incorrectas mucho más de lo esperable. Si dudas y una opción dice **50 %**, **24 horas** o **10 %**, sospecha de ella.';

  @override
  String get studyTipTrapFiguresEvidence =>
      '«50 %» está en 50 respuestas incorrectas y en 5 correctas; «24 horas», en 33 y 5; «10 %», en 32 y 6.';

  @override
  String get studyTipTwinQuestionsTitle => 'Preguntas gemelas: lee el detalle';

  @override
  String get studyTipTwinQuestionsBody =>
      'Hay preguntas casi idénticas, con las mismas cuatro opciones, en las que cambia **un solo dato**: el tipo de vehículo, su antigüedad o el permiso. Si cambia el dato, cambia la respuesta.';

  @override
  String get studyTipTwinQuestionsEvidence =>
      '28 parejas en el banco, como la frecuencia de la ITV según el vehículo.';

  @override
  String get studyTipKeyFiguresTitle => 'Cifras que el examen repite';

  @override
  String get studyTipKeyFiguresBody =>
      '- **2,5 t**: por debajo, ni tacógrafo ni licencia comunitaria.\n- **750 kg**: el límite del remolque ligero.\n- **400 €**: la factura simplificada y la multa máxima por una infracción leve.\n- **9 h**: la jornada ordinaria máxima y el descanso diario reducido.\n- **21 %**: el IVA del transporte de mercancías.';

  @override
  String get studyTipKeyFiguresEvidence =>
      'Las cantidades que más se repiten en las respuestas correctas de las 4.475 preguntas oficiales.';

  @override
  String get studyTipKeyLawsTitle => 'Seis normas, un cuarto del banco';

  @override
  String get studyTipKeyLawsBody =>
      'Una de cada cuatro preguntas se basa en una de estas: la **Ley 15/2009** del contrato de transporte, la **LOTT** y su reglamento, el **ROTT**, la **Ley de Sociedades de Capital**, el **Plan General de Contabilidad** y el **Código de Comercio**.';

  @override
  String get studyTipKeyLawsEvidence =>
      'Según la norma que cita cada una de las 4.475 preguntas oficiales.';

  @override
  String get studyTipBiggestSectionTitle =>
      'Gestión comercial y financiera: 1 de cada 4';

  @override
  String get studyTipBiggestSectionBody =>
      'Es el bloque con más preguntas del banco, **un 25 %**. Tiene más que derecho civil y derecho fiscal juntos.';

  @override
  String get studyTipBiggestSectionEvidence =>
      '1.118 de las 4.475 preguntas oficiales.';

  @override
  String get studyTipMiddleValuesTitle =>
      'Las cifras del medio no son más probables';

  @override
  String get studyTipMiddleValuesBody =>
      'Se dice que, cuando las cuatro opciones son cifras, la correcta suele estar en medio. En este banco **no es así**: acierta casi igual que al azar. Mejor apréndete la cifra.';

  @override
  String get studyTipMiddleValuesEvidence =>
      'Correcta en el 57 % de 121 preguntas, frente al 50 % por azar: la diferencia no es significativa.';

  @override
  String get studyTipShortestAnswerTitle =>
      'La respuesta más corta no dice nada';

  @override
  String get studyTipShortestAnswerBody =>
      'No es la correcta **ni más ni menos** que las demás. Su longitud no te ayuda a decidir.';

  @override
  String get studyTipShortestAnswerEvidence =>
      'Correcta en el 23 % de 2.256 preguntas, frente al 25 % por azar.';

  @override
  String get studyTipHedgeWordsTitle =>
      '«Puede» o «salvo» no delatan la correcta';

  @override
  String get studyTipHedgeWordsBody =>
      'Se dice que las respuestas matizadas suelen ser ciertas. Aquí **aciertan como cualquier otra**.';

  @override
  String get studyTipHedgeWordsEvidence =>
      'Correctas el 27 % de 976 respuestas, frente al 25 % por azar.';

  @override
  String get studyTipSimilarOptionsTitle =>
      'Dos opciones casi iguales no esconden la buena';

  @override
  String get studyTipSimilarOptionsBody =>
      'Cuando dos opciones se diferencian en una o dos palabras, la correcta **no está entre ellas** más que por azar.';

  @override
  String get studyTipSimilarOptionsEvidence =>
      'Una de las dos es correcta en el 47 % de 463 preguntas, frente al 50 % por azar.';

  @override
  String get studyTipAnswerLetterTitle => 'Ninguna letra acierta más';

  @override
  String get studyTipAnswerLetterBody =>
      'En el examen, la **A**, la **B**, la **C** y la **D** son la respuesta correcta casi por igual. No elijas por la letra.';

  @override
  String get studyTipAnswerLetterEvidence =>
      'Cada letra es la correcta entre el 24 % y el 26 % de las 4.475 preguntas oficiales.';

  @override
  String get studyTipPromptWordsTitle =>
      'Repetir palabras del enunciado no la delata';

  @override
  String get studyTipPromptWordsBody =>
      'La opción que repite más palabras de la pregunta **no acierta más** que las demás.';

  @override
  String get studyTipPromptWordsEvidence =>
      'Correcta en el 24 % de 1.158 preguntas, frente al 25 % por azar.';
}
