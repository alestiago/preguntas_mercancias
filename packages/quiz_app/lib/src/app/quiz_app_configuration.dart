import 'package:flutter/widgets.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../onboarding/onboarding_content.dart';
import 'quiz_app_illustrations.dart';

/// Everything that makes one app different from another.
///
/// Features read it instead of asking which app they are in.
@immutable
final class QuizAppConfiguration {
  QuizAppConfiguration({
    required this.title,
    required this.theme,
    required this.questionBank,
    required this.storageName,
    required this.onboarding,
    this.questionCredits,
    this.illustrations = const QuizAppIllustrations(),
  }) : assert(
         questionBank.exams.isNotEmpty,
         'Home offers the first exam of the bank.',
       ),
       assert(
         _hasDistinctExamIds(questionBank),
         'Preset ids must differ from each other and from exam ids.',
       );

  final String title;
  final UiKitThemeData theme;
  final QuestionBankManifest questionBank;

  /// Names the database and prefixes preferences. Changing it after release
  /// makes users lose their progress.
  final String storageName;
  final OnboardingContent onboarding;

  /// Where the questions come from, when that must be cited.
  final String? questionCredits;

  /// Pictures for calm moments. Optional, one by one.
  final QuizAppIllustrations illustrations;

  /// The exam that home offers. Users can't change it (ADR 0008).
  ExamSpecification get mainExam => questionBank.exams.first;

  static bool _hasDistinctExamIds(QuestionBankManifest questionBank) {
    final ids = [
      for (final exam in questionBank.exams) exam.id,
      for (final preset in questionBank.defaultExamPresets) preset.id,
    ];
    return ids.toSet().length == ids.length &&
        !ids.any((id) => id.startsWith(ExamPreset.customIdPrefix));
  }
}
