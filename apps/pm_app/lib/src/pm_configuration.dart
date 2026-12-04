import 'package:pm_questions_bank/pm_questions_bank.dart';
import 'package:quiz_app/quiz_app.dart';

import '../gen/assets.gen.dart';
import 'illustrations/pm_illustrations.dart';
import 'onboarding/onboarding_road.dart';
import 'theme/pm_theme.dart';

/// Preguntas Mercancías.
final pmConfiguration = QuizAppConfiguration(
  title: 'Preguntas Mercancias',
  theme: PmTheme.light,
  questionBank: pmQuestionBank,
  storageName: 'preguntas_mercancias',
  illustrations: QuizAppIllustrations(
    home: PmIllustrations.image(Assets.illustrations.pallet),
    emptyExamHistory: PmIllustrations.image(Assets.illustrations.truckKeys),
    search: PmIllustrations.image(Assets.illustrations.roadMap),
    loadFailure: PmIllustrations.image(Assets.illustrations.trafficCone),
  ),
  onboarding: OnboardingContent(
    illustrationBuilder: (context, page, pageCount) =>
        OnboardingRoad(page: page, pageCount: pageCount),
    steps: [
      const OnboardingStep(
        title: 'Prepara el examen de mercancías',
        body:
            'Todas las preguntas del banco oficial, organizadas por materias, '
            'en tu bolsillo. Sin papeles ni apuntes sueltos.',
      ),
      const OnboardingStep(
        title: 'Practica a tu ritmo',
        body:
            'Responde por materias y continúa donde lo dejaste. Cada pregunta '
            'indica la norma en la que se basa.',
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
            'Haz simulacros de ${pmQuestionBank.exams.first.questionCount} '
            'preguntas como en el examen. Todo funciona sin conexión y tus '
            'datos se quedan en tu dispositivo.',
      ),
    ],
  ),
);
