import 'package:equatable/equatable.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'exam_result_settings.dart';

/// A simulacro in progress, saved so that it can continue later (ADR 0009).
final class ExamAttemptRecord extends Equatable {
  ExamAttemptRecord({
    required this.id,
    required this.examId,
    required this.settings,
    required this.startedAt,
    required this.updatedAt,
    required this.elapsedTime,
    required this.currentPosition,
    required Iterable<ExamAttemptQuestionRecord> questions,
  }) : questions = List.unmodifiable(questions) {
    if (this.questions.isEmpty) {
      throw ArgumentError.value(questions, 'questions', 'Must not be empty.');
    }
    RangeError.checkValidIndex(
      currentPosition,
      this.questions,
      'currentPosition',
    );
  }

  /// The session id that its answers carry as `examSessionId`, and that its
  /// result will have.
  final int id;

  /// The `ExamSpecification.id` it follows.
  final String examId;

  /// A copy of the settings it follows.
  final ExamResultSettings settings;
  final DateTime startedAt;

  /// When it was last saved.
  final DateTime updatedAt;

  /// The time spent answering, without the time paused.
  final Duration elapsedTime;

  /// The position in [questions] of the question shown when it was saved.
  final int currentPosition;

  /// In the order they are asked.
  final List<ExamAttemptQuestionRecord> questions;

  int get answeredCount =>
      questions.where((question) => question.selectedOption != null).length;

  @override
  List<Object?> get props => [
    id,
    examId,
    settings,
    startedAt,
    updatedAt,
    elapsedTime,
    currentPosition,
    questions,
  ];
}

/// One question of a simulacro in progress.
final class ExamAttemptQuestionRecord extends Equatable {
  ExamAttemptQuestionRecord({
    required this.questionCode,
    required this.section,
    required Iterable<QuestionOption> answerOrder,
    this.selectedOption,
  }) : answerOrder = List.unmodifiable(answerOrder);

  final String questionCode;
  final String section;

  /// The question's options in the order they are shown.
  final List<QuestionOption> answerOrder;

  /// The chosen option, or null while unanswered.
  final QuestionOption? selectedOption;

  @override
  List<Object?> get props => [
    questionCode,
    section,
    answerOrder,
    selectedOption,
  ];
}
