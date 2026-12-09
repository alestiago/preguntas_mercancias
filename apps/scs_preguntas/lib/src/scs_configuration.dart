import 'package:quiz_app/quiz_app.dart';
import 'package:scs_enfermero_questions_bank/scs_enfermero_questions_bank.dart';

import '../gen/assets.gen.dart';
import '../l10n/app_localizations.dart';
import 'illustrations/scs_illustrations.dart';
import 'scs_study_tips.dart';
import 'theme/scs_theme.dart';

/// Preguntas SCS Enfermería.
final scsConfiguration = QuizAppConfiguration(
  title: (context) => ScsLocalizations.of(context).appTitle,
  localizationsDelegates: const [ScsLocalizations.delegate],
  theme: ScsTheme.light,
  questionBank: scsEnfermeroQuestionBank,
  storageName: 'scs_preguntas',
  // The SCS allows reuse if the source is cited. See the bank's README.
  questionCredits: (context) => ScsLocalizations.of(context).questionCredits,
  illustrations: QuizAppIllustrations(
    home: ScsIllustrations.image(Assets.illustrations.clipboard),
    emptyExamHistory: ScsIllustrations.image(Assets.illustrations.fileBox),
    search: ScsIllustrations.image(Assets.illustrations.magnifier),
    loadFailure: ScsIllustrations.image(Assets.illustrations.plaster),
  ),
  onboarding: (context) {
    final l10n = ScsLocalizations.of(context);
    return OnboardingContent(
      steps: [
        OnboardingStep(
          title: l10n.onboardingQuestionsTitle,
          body: l10n.onboardingQuestionsBody,
          illustration: ScsIllustrations.image(Assets.illustrations.examPaper),
        ),
        OnboardingStep(
          title: l10n.onboardingNoAdsTitle,
          body: l10n.onboardingNoAdsBody,
          illustration: ScsIllustrations.image(
            Assets.illustrations.televisionNoAds,
          ),
        ),
        OnboardingStep(
          title: l10n.onboardingExamTitle,
          body: l10n.onboardingExamBody(
            scsEnfermeroQuestionBank.exams.first.questionCount,
          ),
          illustration: ScsIllustrations.image(
            Assets.illustrations.clipboardTilted,
          ),
        ),
      ],
      answerShuffleIllustration: ScsIllustrations.image(
        Assets.illustrations.answerShuffle,
      ),
    );
  },
  studyTips: scsStudyTips,
);
