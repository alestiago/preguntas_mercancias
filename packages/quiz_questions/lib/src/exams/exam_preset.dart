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
    this.scoring = const PointsExamScoring(),
    this.draw = const BalancedBySectionExamDraw(),
    this.termDefinitions = const AvailableExamTermDefinitions(),
  }) : assert(questionCount > 0, 'A preset needs at least one question.');

  /// Starts the id of every preset that a user creates, so it never equals
  /// the id of a built-in preset or of an exam.
  static const customIdPrefix = 'custom-';

  /// The presets a bank ships when it has no reason for others: a short
  /// review, a long simulacro and a marathon. Their ids are stored user data
  /// (ADR 0008).
  static const standardPresets = [
    ExamPreset(
      id: 'quick',
      name: 'Repaso rápido',
      questionCount: 10,
      feedback: ImmediateExamFeedback(),
    ),
    ExamPreset(id: 'long', name: 'Simulacro largo', questionCount: 60),
    ExamPreset(id: 'marathon', name: 'Maratón', questionCount: 120),
  ];

  /// Stored user data: it must not change once released.
  final String id;
  final String name;

  /// How many questions to draw. A simulacro has fewer if there aren't as
  /// many to draw from.
  final int questionCount;
  final ExamFeedback feedback;

  /// How its answers become a score. By default, as the official exam: each
  /// correct answer adds one point.
  final ExamScoring scoring;

  /// Which questions it asks. By default, any, balanced by section.
  final ExamDraw draw;

  /// Whether its prompts link their glossary terms. Unlike the official exam,
  /// a preset keeps them by default: it is for studying.
  final ExamTermDefinitions termDefinitions;

  /// The rules of a simulacro that follows this preset. Rules a preset
  /// doesn't choose keep their defaults.
  ExamSpecification toExamSpecification() {
    return ExamSpecification(
      id: id,
      questionCount: questionCount,
      feedback: feedback,
      scoring: scoring,
      draw: draw,
      termDefinitions: termDefinitions,
    );
  }

  ExamPreset copyWith({
    String? name,
    int? questionCount,
    ExamFeedback? feedback,
    ExamScoring? scoring,
    ExamDraw? draw,
    ExamTermDefinitions? termDefinitions,
  }) {
    return ExamPreset(
      id: id,
      name: name ?? this.name,
      questionCount: questionCount ?? this.questionCount,
      feedback: feedback ?? this.feedback,
      scoring: scoring ?? this.scoring,
      draw: draw ?? this.draw,
      termDefinitions: termDefinitions ?? this.termDefinitions,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    questionCount,
    feedback,
    scoring,
    draw,
    termDefinitions,
  ];
}
