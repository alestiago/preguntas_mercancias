part of 'widgetbook_fixtures.dart';

StudyTip _studyTip(StudyTipKind kind) {
  return StudyTip(
    id: 'sample',
    kind: kind,
    title: '«Todas son correctas» suele ser la buena',
    body:
        'Cuando aparece entre las opciones, es la respuesta correcta '
        '**casi 2 de cada 3 veces**. Si dudas entre ella y otra, '
        'apuesta por ella.',
    evidence:
        'Correcta en el 64 % de las 401 preguntas oficiales que la tienen.',
    illustration: const Placeholder(),
  );
}
