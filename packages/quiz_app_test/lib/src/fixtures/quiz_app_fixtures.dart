import 'package:flutter/widgets.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

part 'exam_attempt_fixtures.dart';
part 'exam_result_fixtures.dart';
part 'glossary_fixtures.dart';
part 'progress_fixtures.dart';
part 'question_fixtures.dart';
part 'test_configuration.dart';

/// Data for tests: questions, a glossary, exam records and a configuration
/// that belongs to no product.
///
/// Each fixture is a private function or value in a part file of this
/// library, published here under a short name. To add one, write it in the
/// part file of its kind and add a member here.
abstract final class QuizAppFixtures {
  // Configuration (test_configuration.dart).

  /// The bank's only exam: a simulacro of 30 questions.
  static const exam = _exam;

  /// A bank that belongs to no product, with sections 1A to 1H and [exam].
  static const questionBank = _questionBank;

  /// A theme that belongs to no product.
  static final theme = _theme;

  /// The configuration of an app on [questionBank], with no credits and no
  /// study tips.
  static final configuration = _buildConfiguration();

  /// [configuration] with another bank, credits or study tips.
  static const buildConfiguration = _buildConfiguration;

  // Questions (question_fixtures.dart).

  /// An option of a question that is not its correct one, to answer it
  /// wrongly.
  static const wrongOptionFor = _wrongOptionFor;

  /// Two questions of section 1A.
  static const questions = _questions;

  /// [questions] and a third question of section 1A.
  static const homeQuestions = _homeQuestions;

  /// A question whose prompt and answers take several lines, to check that
  /// the content scrolls.
  static const longQuestion = _longQuestion;

  /// One question of section 1A and one of section 1B.
  static const reviewQuestions = _reviewQuestions;

  /// [reviewQuestions] of one section, or all of them when it is null, as
  /// the app loads the questions to review.
  static const loadReviewQuestions = _loadReviewQuestions;

  /// That many questions of section 1A, numbered from 1.
  static const manyQuestions = _manyQuestions;

  /// Eight questions of each section of [questionBank], enough for an exam.
  static const simulacroQuestions = _simulacroQuestions;

  // Glossary (glossary_fixtures.dart).

  /// A glossary with one term, EPOC, which [questionWithGlossaryTerm] links
  /// to.
  static const glossary = _glossary;

  /// A question whose prompt mentions EPOC, the term of [glossary].
  static const questionWithGlossaryTerm = _questionWithGlossaryTerm;

  // Progress (progress_fixtures.dart).

  /// An answer to a question, right unless `correct` is false, when it picks
  /// [wrongOptionFor] it. `selectedOption` picks the answer instead. Without
  /// `answeredAt`, it was answered now.
  static const answerRecord = _answerRecord;

  /// The progress of a question answered once, right unless `correct` is
  /// false, when its last answer was [wrongOptionFor] it. `correctAttempts`
  /// and `incorrectAttempts` give a longer history, and `answeredAt` when
  /// (2026 by default).
  static const progress = _progress;

  // Exam records (exam_attempt_fixtures.dart, exam_result_fixtures.dart).

  /// A simulacro of some questions in progress, as the app saves it
  /// (ADR 0009).
  ///
  /// The first `answeredCount` questions are answered with their correct
  /// option, and each question shows its answers in source order unless
  /// `answerOrders` gives another, by question code.
  static const examAttempt = _examAttempt;

  /// Saves a finished exam of some questions in a store, as the app does when
  /// a simulacro finishes: the first question answered correctly, the second
  /// one wrongly, and the rest left unanswered.
  ///
  /// Its id is `startedAt` in microseconds since epoch, like the app's.
  /// Without `settings`, it was the bank's own exam, with results at the end.
  /// Its score follows the scoring of its settings.
  static const saveExamResult = _saveExamResult;
}
