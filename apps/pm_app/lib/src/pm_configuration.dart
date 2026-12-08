import 'package:flutter/widgets.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:transporte_mercancias_questions_bank/transporte_mercancias_questions_bank.dart';

import '../gen/assets.gen.dart';
import 'illustrations/pm_illustrations.dart';
import 'theme/pm_theme.dart';

/// Preguntas Mercancías.
final pmConfiguration = QuizAppConfiguration(
  title: 'Preguntas Mercancias',
  theme: PmTheme.light,
  questionBank: transporteMercanciasQuestionBank,
  storageName: 'preguntas_mercancias',
  illustrations: QuizAppIllustrations(
    home: PmIllustrations.image(Assets.illustrations.pallet),
    emptyExamHistory: PmIllustrations.image(Assets.illustrations.truckKeys),
    search: PmIllustrations.image(Assets.illustrations.roadMap),
    loadFailure: PmIllustrations.image(Assets.illustrations.trafficCone),
  ),
  onboarding: OnboardingContent(
    steps: [
      OnboardingStep(
        title: 'Aumenta tus opciones de aprobar',
        body:
            'Prepara el examen de mercancías con las 4000+ preguntas '
            'oficiales del Ministerio de Transportes.',
        emphasized: ['Ministerio de Transportes'],
        illustration: PmIllustrations.image(Assets.illustrations.examPaper),
      ),
      OnboardingStep(
        title: 'Sin anuncios',
        body:
            'Nada interrumpe tu estudio. Sin registro y sin conexión: tus '
            'datos se quedan en tu móvil.',
        illustration: PmIllustrations.image(
          Assets.illustrations.televisionNoAds,
        ),
      ),
      OnboardingStep(
        title: 'Llega al examen con confianza',
        body:
            'Haz simulacros de ${transporteMercanciasQuestionBank.exams.first.questionCount} '
            'preguntas como en el examen y mira cómo sube tu nota.',
        // TODO(product): replace with the final illustration.
        illustration: const Placeholder(),
      ),
    ],
  ),
);
