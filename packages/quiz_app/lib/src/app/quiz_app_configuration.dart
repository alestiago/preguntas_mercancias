import 'package:flutter/widgets.dart';
import 'package:flutter_kit/flutter_kit.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../onboarding/onboarding_content.dart';
import '../tips/study_tip.dart';
import 'quiz_app_illustrations.dart';

/// Everything that makes one app different from another.
///
/// Features read it instead of asking which app they are in. Its text comes
/// from the app's own localizations ([localizationsDelegates]), so text fields
/// are [Localized] and read under the app, such as `title(context)`.
@immutable
final class QuizAppConfiguration {
  QuizAppConfiguration({
    required this.title,
    required this.theme,
    required this.questionBank,
    required this.storageName,
    required this.onboarding,
    this.localizationsDelegates = const [],
    this.questionCredits,
    this.illustrations = const QuizAppIllustrations(),
    this.studyTips = _noStudyTips,
    this.featurePolicy = FeaturePolicy.unrestricted,
  }) : assert(
         questionBank.exams.isNotEmpty,
         'Home offers the first exam of the bank.',
       ),
       assert(
         _hasDistinctExamIds(questionBank),
         'Preset ids must differ from each other and from exam ids.',
       );

  /// The name of the app, shown by the system and on home.
  final Localized<String> title;
  final UiKitThemeData theme;
  final QuestionBankManifest questionBank;

  /// Names the database and prefixes preferences. Changing it after release
  /// makes users lose their progress.
  final String storageName;

  /// The app's own strings, added after the shared `AppLocalizations`.
  final List<LocalizationsDelegate<Object?>> localizationsDelegates;

  final Localized<OnboardingContent> onboarding;

  /// Where the questions come from, when that must be cited.
  final Localized<String>? questionCredits;

  /// Pictures for calm moments. Optional, one by one.
  final QuizAppIllustrations illustrations;

  /// Findings about the app's question bank, each for a page of its own, in
  /// the app's language. Their ids must differ. When the app shows them is not
  /// decided yet.
  final Localized<List<StudyTip>> studyTips;

  /// What users get for free, and what each purchase adds (ADR 0012).
  /// Everything is unlimited by default, for an app that sells nothing.
  /// Features never read it: they ask `EntitlementRepository`, which is made
  /// with it.
  final FeaturePolicy featurePolicy;

  /// The exam that home offers. Users can't change it (ADR 0008).
  ExamSpecification get mainExam => questionBank.exams.first;

  static List<StudyTip> _noStudyTips(BuildContext _) => const [];

  static bool _hasDistinctExamIds(QuestionBankManifest questionBank) {
    final ids = [
      for (final exam in questionBank.exams) exam.id,
      for (final preset in questionBank.defaultExamPresets) preset.id,
    ];
    return ids.toSet().length == ids.length &&
        !ids.any((id) => id.startsWith(ExamPreset.customIdPrefix));
  }
}
