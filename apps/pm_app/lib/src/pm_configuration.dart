import 'package:flutter/widgets.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:transporte_mercancias_questions_bank/transporte_mercancias_questions_bank.dart';

import '../gen/assets.gen.dart';
import '../l10n/app_localizations.dart';
import 'illustrations/pm_illustrations.dart';
import 'pm_feature_policy.dart';
import 'pm_study_tips.dart';
import 'theme/pm_theme.dart';

/// Preguntas Mercancías.
final pmConfiguration = QuizAppConfiguration(
  title: (context) => PmLocalizations.of(context).appTitle,
  localizationsDelegates: const [PmLocalizations.delegate],
  theme: PmTheme.light,
  questionBank: transporteMercanciasQuestionBank,
  storageName: 'preguntas_mercancias',
  illustrations: QuizAppIllustrations(
    home: PmIllustrations.image(Assets.illustrations.pallet),
    emptyExamHistory: PmIllustrations.image(Assets.illustrations.truckKeys),
    search: PmIllustrations.image(Assets.illustrations.roadMap),
    loadFailure: PmIllustrations.image(Assets.illustrations.trafficCone),
  ),
  onboarding: (context) {
    final l10n = PmLocalizations.of(context);
    return OnboardingContent(
      steps: [
        OnboardingStep(
          title: l10n.onboardingQuestionsTitle,
          body: l10n.onboardingQuestionsBody,
          illustration: PmIllustrations.image(Assets.illustrations.examPaper),
        ),
        OnboardingStep(
          title: l10n.onboardingNoAdsTitle,
          body: l10n.onboardingNoAdsBody,
          illustration: PmIllustrations.image(
            Assets.illustrations.televisionNoAds,
          ),
        ),
        OnboardingStep(
          title: l10n.onboardingExamTitle,
          body: l10n.onboardingExamBody(
            transporteMercanciasQuestionBank.exams.first.questionCount,
          ),
          // TODO(product): replace with the final illustration.
          illustration: const Placeholder(),
        ),
      ],
      answerShuffleIllustration: PmIllustrations.image(
        Assets.illustrations.answerShuffle,
      ),
    );
  },
  studyTips: pmStudyTips,
  featurePolicy: pmFeaturePolicy,
);
