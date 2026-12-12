import 'package:exam_preset_repository/exam_preset_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../../shared/state/action_cubit.dart';

/// Saves or deletes one preset. The form itself lives in the page.
///
/// A request while another write runs is ignored on purpose.
final class ExamPresetEditorCubit extends ActionCubit {
  ExamPresetEditorCubit({
    required this.examPresetRepository,
    this.preset,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final ExamPresetRepository examPresetRepository;

  /// The preset being edited, or null for a new one.
  final ExamPreset? preset;
  final DateTime Function() _now;

  /// Saves the preset with these settings. Completes with it as saved, or
  /// with null when the write failed or was ignored.
  Future<ExamPreset?> save({
    required String name,
    required int questionCount,
    required ExamFeedback feedback,
    ExamScoring scoring = const PointsExamScoring(),
    ExamDraw draw = const BalancedBySectionExamDraw(),
    ExamTermDefinitions termDefinitions = const AvailableExamTermDefinitions(),
  }) async {
    final saved = ExamPreset(
      id: preset?.id ?? _newId(),
      name: name,
      questionCount: questionCount,
      feedback: feedback,
      scoring: scoring,
      draw: draw,
      termDefinitions: termDefinitions,
    );
    return await run(() => examPresetRepository.savePreset(saved))
        ? saved
        : null;
  }

  /// Deletes the preset being edited, and completes with whether it did. Does
  /// nothing for a new one.
  Future<bool> delete() async {
    final id = preset?.id;
    return id != null && await run(() => examPresetRepository.deletePreset(id));
  }

  String _newId() =>
      '${ExamPreset.customIdPrefix}${_now().microsecondsSinceEpoch}';
}
