import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

enum ExamPresetEditorStatus { editing, saving, saved, deleted, failure }

@immutable
final class ExamPresetEditorState extends Equatable {
  const ExamPresetEditorState({
    this.status = ExamPresetEditorStatus.editing,
    this.savedPreset,
  });

  final ExamPresetEditorStatus status;

  /// The preset as saved, once [status] is [ExamPresetEditorStatus.saved].
  final ExamPreset? savedPreset;

  bool get isBusy => status == ExamPresetEditorStatus.saving;

  @override
  List<Object?> get props => [status, savedPreset];
}

/// Saves or deletes one preset. The form itself lives in the page.
final class ExamPresetEditorCubit extends Cubit<ExamPresetEditorState> {
  ExamPresetEditorCubit({
    required this.examPresetStore,
    this.preset,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const ExamPresetEditorState());

  final ExamPresetStore examPresetStore;

  /// The preset being edited, or null for a new one.
  final ExamPreset? preset;
  final DateTime Function() _now;

  /// Saves the preset with these settings. A second request while one is
  /// saving is ignored on purpose.
  Future<void> save({
    required String name,
    required int questionCount,
    required ExamFeedback feedback,
  }) async {
    if (state.isBusy) {
      return;
    }
    final saved = ExamPreset(
      id: preset?.id ?? _newId(),
      name: name,
      questionCount: questionCount,
      feedback: feedback,
    );
    await _write(
      () => examPresetStore.savePreset(saved),
      ExamPresetEditorState(
        status: ExamPresetEditorStatus.saved,
        savedPreset: saved,
      ),
    );
  }

  /// Deletes the preset being edited. Does nothing for a new one.
  Future<void> delete() async {
    final id = preset?.id;
    if (id == null || state.isBusy) {
      return;
    }
    await _write(
      () => examPresetStore.deletePreset(id),
      const ExamPresetEditorState(status: ExamPresetEditorStatus.deleted),
    );
  }

  Future<void> _write(
    Future<void> Function() write,
    ExamPresetEditorState done,
  ) async {
    emit(const ExamPresetEditorState(status: ExamPresetEditorStatus.saving));
    try {
      await write();
      emit(done);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const ExamPresetEditorState(status: ExamPresetEditorStatus.failure));
    }
  }

  String _newId() =>
      '${ExamPreset.customIdPrefix}${_now().microsecondsSinceEpoch}';
}
