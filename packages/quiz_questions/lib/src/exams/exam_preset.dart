import 'package:equatable/equatable.dart';

import 'exam_specification.dart';

/// Simulacro settings that the user saved under a name, such as "Maratón"
/// with 120 questions (ADR 0008).
///
/// Each bank ships some (`QuestionBankManifest.defaultExamPresets`). Users may
/// edit them, delete them and add their own.
final class ExamPreset extends Equatable {
  const ExamPreset({
    required this.id,
    required this.name,
    required this.questionCount,
    this.feedback = const EndOfExamFeedback(),
  }) : assert(questionCount > 0, 'A preset needs at least one question.');

  /// Starts the id of every preset that a user creates, so it never equals
  /// the id of a built-in preset or of an exam.
  static const customIdPrefix = 'custom-';

  /// Stored user data: it must not change once released.
  final String id;
  final String name;

  /// How many questions to draw. A simulacro has fewer if there aren't as
  /// many to draw from.
  final int questionCount;
  final ExamFeedback feedback;

  /// The rules of a simulacro that follows this preset. Rules a preset
  /// doesn't choose keep their defaults.
  ExamSpecification toExamSpecification() {
    return ExamSpecification(
      id: id,
      questionCount: questionCount,
      feedback: feedback,
    );
  }

  ExamPreset copyWith({
    String? name,
    int? questionCount,
    ExamFeedback? feedback,
  }) {
    return ExamPreset(
      id: id,
      name: name ?? this.name,
      questionCount: questionCount ?? this.questionCount,
      feedback: feedback ?? this.feedback,
    );
  }

  @override
  List<Object?> get props => [id, name, questionCount, feedback];
}
