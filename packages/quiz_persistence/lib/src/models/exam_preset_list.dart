import 'package:equatable/equatable.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// The simulacro presets of a bank, in the order they are shown.
final class ExamPresetList extends Equatable {
  ExamPresetList({required Iterable<ExamPreset> presets, this.lastUsedId})
    : presets = List.unmodifiable(presets);

  final List<ExamPreset> presets;

  /// The id of the exam or preset of the last simulacro started, if any. It
  /// may name a preset that was deleted since.
  final String? lastUsedId;

  @override
  List<Object?> get props => [presets, lastUsedId];
}
