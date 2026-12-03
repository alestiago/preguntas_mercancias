import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../simulacro_option.dart';

part 'simulacro_setup_state.dart';

/// The choices of the simulacro setup screen: the official exam, the user's
/// presets and, for a search, all its matches (ADR 0008).
final class SimulacroSetupCubit extends Cubit<SimulacroSetupState> {
  SimulacroSetupCubit({
    required this.examPresetStore,
    required this.officialExam,
    this.matchCount,
  }) : super(const SimulacroSetupLoading());

  final ExamPresetStore examPresetStore;
  final ExamSpecification officialExam;

  /// How many questions the search matched, or null when the simulacro draws
  /// from the whole bank. Choices that ask for more are disabled.
  final int? matchCount;

  StreamSubscription<ExamPresetList>? _subscription;

  /// The choice the user made, kept when the presets change. It may name a
  /// preset that isn't listed yet, such as one just created.
  String? _chosenId;

  /// Starts watching the presets, again after a failure.
  void watch() {
    unawaited(_subscription?.cancel());
    if (state is! SimulacroSetupLoading) {
      emit(const SimulacroSetupLoading());
    }
    _subscription = examPresetStore.watchPresets().listen(
      (list) => emit(_readyState(list.presets, lastUsedId: list.lastUsedId)),
      onError: (Object error, StackTrace stackTrace) {
        addError(error, stackTrace);
        emit(SimulacroSetupFailure(error));
      },
    );
  }

  /// Chooses the option [id]. An option that isn't available is ignored.
  void select(String id) {
    _chosenId = id;
    final current = state;
    if (current is SimulacroSetupReady) {
      emit(_readyState(current.presets, lastUsedId: current.lastUsedId));
    }
  }

  /// Remembers [option] as the last one started, for the next setup. A
  /// failure is reported but doesn't stop the simulacro.
  Future<void> recordStarted(SimulacroOption option) async {
    if (!option.isRemembered) {
      return;
    }
    try {
      await examPresetStore.setLastUsedId(option.id);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }

  SimulacroSetupReady _readyState(
    List<ExamPreset> presets, {
    required String? lastUsedId,
  }) {
    bool fits(int questionCount) {
      final count = matchCount;
      return count == null || questionCount <= count;
    }

    final options = <SimulacroOption>[
      OfficialExamOption(
        officialExam,
        isAvailable: fits(officialExam.questionCount),
      ),
      for (final preset in presets)
        PresetOption(preset, isAvailable: fits(preset.questionCount)),
      if (matchCount case final count?)
        AllMatchesOption(officialExam: officialExam, matchCount: count),
    ];
    final available = {
      for (final option in options)
        if (option.isAvailable) option.id,
    };
    // The user's choice, then the last one started, then the first that
    // fits. From a search, all matches is the natural default.
    final selectedId = [
      _chosenId,
      if (matchCount == null) lastUsedId,
      if (matchCount != null) AllMatchesOption.optionId,
      ...available,
    ].firstWhere((id) => available.contains(id), orElse: () => null);

    return SimulacroSetupReady(
      options: options,
      selectedId: selectedId,
      presets: presets,
      lastUsedId: lastUsedId,
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
