import 'package:meta/meta.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../session/practice_session_configuration.dart';
import '../session/session_question_source.dart';
import 'exam_origin.dart';

const practiceLaunchFactory = PracticeLaunchFactory();

@immutable
final class PracticeLaunch {
  PracticeLaunch({
    required this.configuration,
    required this.source,
    this.resumedAttempt,
  }) {
    if (configuration.mode != source.mode) {
      throw ArgumentError(
        'The ${configuration.mode.name} configuration requires a matching question '
        'source, but received ${source.mode.name}.',
      );
    }
    if (resumedAttempt != null && configuration.mode != PracticeMode.exam) {
      throw ArgumentError('Only a simulacro can continue a saved attempt.');
    }
  }

  final PracticeSessionConfiguration configuration;
  final SessionQuestionSource source;

  /// The paused simulacro this launch continues, or null for a new session
  /// (ADR 0009).
  final ExamAttemptRecord? resumedAttempt;
}

final class PracticeLaunchFactory {
  const PracticeLaunchFactory();

  PracticeLaunch standard({
    required QuestionCatalog catalog,
    required bool shuffleAnswers,
    String? initialSection,
  }) {
    return _catalogLaunch(
      catalog: catalog,
      configuration: PracticeSessionConfiguration.standard(
        initialSection: initialSection,
        shuffleAnswers: shuffleAnswers,
      ),
    );
  }

  PracticeLaunch review({
    required QuestionCatalog catalog,
    required bool shuffleAnswers,
    String? initialSection,
  }) {
    return _catalogLaunch(
      catalog: catalog,
      configuration: PracticeSessionConfiguration.review(
        initialSection: initialSection,
        shuffleAnswers: shuffleAnswers,
      ),
    );
  }

  PracticeLaunch pending({
    required QuestionCatalog catalog,
    required bool shuffleAnswers,
    String? initialSection,
    PendingPracticeOptions? options,
  }) {
    return _catalogLaunch(
      catalog: catalog,
      configuration: PracticeSessionConfiguration.pending(
        initialSection: initialSection,
        shuffleAnswers: shuffleAnswers,
        options: options,
      ),
    );
  }

  PracticeLaunch exam({
    required ExamSpecification exam,
    required Iterable<Question> questions,
    required bool shuffleAnswers,
    ExamOrigin origin = const ExamOrigin.officialExam(),
  }) {
    const mode = PracticeMode.exam;
    return PracticeLaunch(
      configuration: PracticeSessionConfiguration.exam(
        exam: exam,
        origin: origin,
        shuffleAnswers: shuffleAnswers,
      ),
      source: FixedSessionQuestionSource(questions: questions, mode: mode),
    );
  }

  /// Continues the paused simulacro [attempt] of [exam] (ADR 0009), with the
  /// questions still in [catalog]. Null when none of them is.
  PracticeLaunch? resumedExam({
    required ExamAttemptRecord attempt,
    required ExamSpecification exam,
    required QuestionCatalog catalog,
    required bool shuffleAnswers,
  }) {
    final questions = [
      for (final question in attempt.questions)
        ?catalog.byCode[question.questionCode],
    ];
    if (questions.isEmpty) {
      return null;
    }
    const mode = PracticeMode.exam;
    return PracticeLaunch(
      configuration: PracticeSessionConfiguration.exam(
        exam: exam,
        origin: ExamOrigin.ofResult(attempt.settings),
        shuffleAnswers: shuffleAnswers,
      ),
      source: FixedSessionQuestionSource(questions: questions, mode: mode),
      resumedAttempt: attempt,
    );
  }

  /// Practice of [questions] until each is answered correctly, such as the
  /// questions missed in a simulacro.
  PracticeLaunch mistakeReview({
    required Iterable<Question> questions,
    required bool shuffleAnswers,
  }) {
    const mode = PracticeMode.mistakeReview;
    return PracticeLaunch(
      configuration: PracticeSessionConfiguration.mistakeReview(
        shuffleAnswers: shuffleAnswers,
      ),
      source: FixedSessionQuestionSource(questions: questions, mode: mode),
    );
  }

  PracticeLaunch singleQuestion({
    required Question question,
    required bool shuffleAnswers,
  }) {
    const mode = PracticeMode.singleQuestion;
    return PracticeLaunch(
      configuration: PracticeSessionConfiguration.singleQuestion(
        shuffleAnswers: shuffleAnswers,
      ),
      source: FixedSessionQuestionSource(questions: [question], mode: mode),
    );
  }

  PracticeLaunch _catalogLaunch({
    required QuestionCatalog catalog,
    required PracticeSessionConfiguration configuration,
  }) {
    return PracticeLaunch(
      configuration: configuration,
      source: CatalogSessionQuestionSource(
        catalog: catalog,
        mode: configuration.mode,
      ),
    );
  }
}
