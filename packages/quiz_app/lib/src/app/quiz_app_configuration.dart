import 'package:flutter/widgets.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../onboarding/onboarding_content.dart';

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
  }) : assert(
         questionBank.exams.isNotEmpty,
         'Home offers the first exam of the bank.',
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

  /// The exam that home offers.
  ExamSpecification get mainExam => questionBank.exams.first;
}
