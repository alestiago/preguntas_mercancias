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
    illustrationBuilder: (context, page, pageCount) =>
        ScsOnboardingIllustration(page: page, pageCount: pageCount),
    steps: [
      const OnboardingStep(
        title: 'Prepara el examen de Enfermería del SCS',
        body:
            'Las 540 preguntas del repertorio oficial del Servicio Canario de '
            'la Salud, en tu bolsillo. Sin papeles ni apuntes sueltos.',
      ),
      const OnboardingStep(
        title: 'Practica a tu ritmo',
        body:
            'Responde las preguntas pendientes y continúa donde lo dejaste '
            'cuando quieras.',
      ),
      const OnboardingStep(
        title: 'Los fallos vuelven hasta que los aciertas',
        body:
            'Las preguntas que fallas se repiten hasta que las respondes bien. '
            'Tu progreso muestra lo que ya dominas y lo que te queda.',
      ),
      OnboardingStep(
        title: 'Ponte a prueba',
        body:
            'Haz simulacros de '
            '${scsEnfermeroQuestionBank.exams.first.questionCount} preguntas '
            'al azar. Todo funciona sin conexión y tus datos se quedan en tu '
            'dispositivo.',
      ),
    ],
  ),
);
