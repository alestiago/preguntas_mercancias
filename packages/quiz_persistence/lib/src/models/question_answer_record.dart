import 'package:equatable/equatable.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'exam_result_record.dart';

final class QuestionAnswerRecord extends Equatable {
  QuestionAnswerRecord({
    required this.questionCode,
    required this.section,
    required this.selectedOption,
    required this.correctOption,
    DateTime? answeredAt,
    this.examSessionId,
  }) : answeredAt = answeredAt ?? DateTime.now();

  final String questionCode;
  final String section;
  final QuestionOption selectedOption;
  final QuestionOption correctOption;
  final DateTime answeredAt;

  /// The simulacro this answer was given in, or null outside one. A finished
  /// simulacro has an [ExamResultRecord] with this id; an abandoned one has
  /// none.
  final int? examSessionId;

  bool get isCorrect => selectedOption == correctOption;

  @override
  List<Object?> get props => [
    questionCode,
    section,
    selectedOption,
    correctOption,
    answeredAt,
    examSessionId,
  ];
}
