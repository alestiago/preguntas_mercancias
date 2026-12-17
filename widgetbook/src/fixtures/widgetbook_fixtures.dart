import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:quiz_app/component_library.dart';
import 'package:quiz_app_test/fixtures.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

part 'account_fixtures.dart';
part 'glossary_fixtures.dart';
part 'history_fixtures.dart';
part 'progress_fixtures.dart';
part 'question_fixtures.dart';
part 'study_tip_fixtures.dart';

/// Data for stories, written to look real: Spanish questions as long as the
/// bank's, a glossary term with a full definition, fixed dates.
///
/// It builds on `QuizAppFixtures` (`package:quiz_app_test/fixtures.dart`),
/// which stories use directly for what they share with tests, such as
/// `QuizAppFixtures.wrongOptionFor` or `QuizAppFixtures.exam`.
///
/// As there, each fixture is a private function or value in a part file of
/// this library, one file per kind, published here under a short name.
abstract final class WidgetbookFixtures {
  /// Sample profile and subscription shown in the account previews.
  static const account = _account;
  static final accountDevices = _accountDevices;
  static final accountPurchase = _accountPurchase;

  // Questions (question_fixtures.dart).

  /// A question about transport documents whose correct option is C. Its code
  /// is `<section>-<index>`, such as `1A-001`.
  static const question = _question;

  /// [question] with a prompt of several lines.
  static const longQuestion = _longQuestion;

  /// [question] with a code too long for one line.
  static const longCodeQuestion = _longCodeQuestion;

  /// How a question shows its answers: in source order, or shuffled with a
  /// fixed seed, so a story always looks the same.
  static const presentation = _presentation;

  /// The verdict on [question], answered right or wrong.
  static const verdictBanner = _verdictBanner;

  // Glossary (glossary_fixtures.dart).

  /// A glossary with one term, EPOC, with a full definition and its source.
  static final glossary = _glossary;

  /// A question whose prompt links EPOC to its definition in [glossary].
  static const questionWithGlossaryTerm = _questionWithGlossaryTerm;

  // Progress (progress_fixtures.dart).

  /// Home data for a bank of that many correct, incorrect and unanswered
  /// questions, counted by the real `HomeData`.
  static const homeProgress = _homeProgress;

  /// The status of each question of a session: that many correct, then
  /// incorrect, then unanswered.
  static const sessionSegments = _sessionSegments;

  /// A finished simulacro of that many correct, incorrect and unanswered
  /// questions, in that order.
  static const summary = _summary;

  // History (history_fixtures.dart).

  /// The day the history stories happen, fixed so they always look the same.
  static final historyDate = _historyDate;

  /// A day of the answer history with `entryCount` answers, alternately wrong
  /// and right, the last one to a question no longer in the bank when
  /// `includeMissingQuestion`.
  static const historySection = _historySection;

  // Study tips (study_tip_fixtures.dart).

  /// A study tip of that kind, with sample text and a placeholder
  /// illustration.
  static const studyTip = _studyTip;
}
