import 'package:quiz_app/quiz_app.dart';
import 'package:scs_enfermero_questions_bank/scs_enfermero_questions_bank.dart';

import '../gen/assets.gen.dart';
import 'illustrations/scs_illustrations.dart';
import 'theme/scs_theme.dart';

/// Preguntas SCS Enfermería.
final scsConfiguration = QuizAppConfiguration(
  title: 'Preguntas SCS Enfermería',
  theme: ScsTheme.light,
  questionBank: scsEnfermeroQuestionBank,
  storageName: 'scs_preguntas',
  // The SCS allows reuse if the source is cited. See the bank's README.
  questionCredits:
      'Repertorio definitivo de preguntas de Enfermería del Servicio Canario '
      'de la Salud (Gobierno de Canarias), certificado el 30/11/2023. Esta app '
      'no es oficial ni está vinculada al Servicio Canario de la Salud.',
  illustrations: QuizAppIllustrations(
    home: ScsIllustrations.image(Assets.illustrations.clipboard),
    emptyExamHistory: ScsIllustrations.image(Assets.illustrations.fileBox),
    search: ScsIllustrations.image(Assets.illustrations.magnifier),
    loadFailure: ScsIllustrations.image(Assets.illustrations.plaster),
  ),
  onboarding: OnboardingContent(
    steps: [
      OnboardingStep(
        title: 'Aumenta tus opciones de aprobar',
        body:
            'Prepara el examen de Enfermería con las 500+ preguntas oficiales '
            'del Servicio Canario de la Salud.',
        emphasized: ['Servicio Canario de la Salud'],
        illustration: ScsIllustrations.image(Assets.illustrations.examPaper),
      ),
      OnboardingStep(
        title: 'Sin anuncios',
        body:
            'Nada interrumpe tu estudio. Sin registro y sin conexión: tus '
            'datos se quedan en tu móvil.',
        illustration: ScsIllustrations.image(
          Assets.illustrations.televisionNoAds,
        ),
      ),
      OnboardingStep(
        title: 'Llega al examen con confianza',
        body:
            'Haz simulacros de '
            '${scsEnfermeroQuestionBank.exams.first.questionCount} preguntas '
            'al azar y mira cómo sube tu nota.',
        illustration: ScsIllustrations.image(
          Assets.illustrations.clipboardTilted,
        ),
      ),
    ],
  ),
);
