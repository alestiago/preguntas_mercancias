import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// Where a simulacro's rules and questions came from, saved with its result
/// (ADR 0008).
@immutable
final class ExamOrigin extends Equatable {
  const ExamOrigin({this.presetName, this.searchText});

  /// The bank's own exam, drawn from the whole bank.
  const ExamOrigin.officialExam() : presetName = null, searchText = null;

  /// The origin of a saved result.
  ExamOrigin.ofResult(ExamResultSettings settings)
    : presetName = settings.presetName,
      searchText = settings.searchText;

  /// The preset the rules came from, or null for the bank's own exam.
  final String? presetName;

  /// The search whose matches the questions were drawn from, or null for the
  /// whole bank.
  final String? searchText;

  /// The copy of the settings of a simulacro of [exam] from this origin.
  ExamResultSettings settingsFor(ExamSpecification exam) {
    return ExamResultSettings(
      presetName: presetName,
      questionCount: exam.questionCount,
      feedback: exam.feedback,
      searchText: searchText,
      scoring: exam.scoring,
      draw: exam.draw,
      termDefinitions: exam.termDefinitions,
    );
  }

  @override
  List<Object?> get props => [presetName, searchText];
}
