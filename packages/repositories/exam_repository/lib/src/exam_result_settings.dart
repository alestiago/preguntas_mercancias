import 'package:equatable/equatable.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// A copy of the settings that a saved exam followed (ADR 0008).
///
/// It is copied when the exam finishes, so editing or deleting the preset
/// later doesn't change the result.
final class ExamResultSettings extends Equatable {
  const ExamResultSettings({
    required this.questionCount,
    required this.feedback,
    this.presetName,
    this.searchText,
    this.scoring = const PointsExamScoring(),
    this.draw = const BalancedBySectionExamDraw(),
    this.termDefinitions = const AvailableExamTermDefinitions(),
  });

  /// The settings of the bank's own [exam], drawn from the whole bank.
  ExamResultSettings.officialExam(ExamSpecification exam)
    : this(
        questionCount: exam.questionCount,
        feedback: exam.feedback,
        scoring: exam.scoring,
        draw: exam.draw,
        termDefinitions: exam.termDefinitions,
      );

  /// The preset's name, or null for the bank's own exam.
  final String? presetName;

  /// How many questions the settings asked for. The exam may have had fewer,
  /// when there weren't as many to draw from.
  final int questionCount;
  final ExamFeedback feedback;

  /// The search whose matches the questions were drawn from, or null when
  /// they were drawn from the whole bank.
  final String? searchText;

  /// How its answers became a score. The result's points come from it and
  /// its counts.
  final ExamScoring scoring;

  /// Which questions it favored when they were drawn.
  final ExamDraw draw;

  /// Whether its prompts linked their glossary terms. By default they did, as
  /// in every simulacro saved before simulacros could hide them.
  final ExamTermDefinitions termDefinitions;

  /// Whether the exam was the bank's own, drawn from the whole bank. Only
  /// these scores are comparable with each other.
  bool get isOfficialExam => presetName == null && searchText == null;

  @override
  List<Object?> get props => [
    presetName,
    questionCount,
    feedback,
    searchText,
    scoring,
    draw,
    termDefinitions,
  ];
}
