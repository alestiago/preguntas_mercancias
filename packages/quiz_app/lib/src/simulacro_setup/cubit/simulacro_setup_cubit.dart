import 'package:bloc/bloc.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../../shared/state/stream_watching.dart';
import '../simulacro_option.dart';

/// The choices of the simulacro setup screen: the official exam, the user's
/// presets and, for a search, all its matches (ADR 0008).
final class SimulacroSetupCubit extends Cubit<AsyncState<SimulacroChoices>>
    with StreamWatching {
  SimulacroSetupCubit({
    required this.examPresetStore,
    required this.officialExam,
    this.matchCount,
  }) : super(const AsyncState.loading());

  final ExamPresetStore examPresetStore;
  final ExamSpecification officialExam;

  /// How many questions the search matched, or null when the simulacro draws
  /// from the whole bank. Choices that ask for more are disabled.
  final int? matchCount;

  /// The choice the user made, kept when the presets change. It may name a
  /// preset that isn't listed yet, such as one just created.
  String? _chosenId;

  /// Starts watching the presets, again after a failure.
  void watch() {
    if (state is! AsyncLoading<SimulacroChoices>) {
      emit(const AsyncState.loading());
    }
    listenTo(
      examPresetStore.watchPresets(),
      onData: (list) => emit(
        AsyncState.data(_choices(list.presets, lastUsedId: list.lastUsedId)),
      ),
      onError: (error) => emit(AsyncState.failure(error)),
    );
  }

  /// Chooses the option [id]. An option that isn't available is ignored.
  void select(String id) {
    _chosenId = id;
    if (state.valueOrNull case final current?) {
      emit(
        AsyncState.data(
          _choices(current.presets, lastUsedId: current.lastUsedId),
        ),
      );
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

  SimulacroChoices _choices(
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

    return SimulacroChoices(
      options: options,
      selectedId: selectedId,
      presets: presets,
      lastUsedId: lastUsedId,
    );
  }
}

/// The options of the setup, and the one chosen.
@immutable
final class SimulacroChoices extends Equatable {
  SimulacroChoices({
    required Iterable<SimulacroOption> options,
    required this.selectedId,
    required Iterable<ExamPreset> presets,
    required this.lastUsedId,
  }) : options = List.unmodifiable(options),
       presets = List.unmodifiable(presets);

  /// In the order they are shown: the official exam first.
  final List<SimulacroOption> options;

  /// The chosen option, or null when none is available.
  final String? selectedId;

  /// The saved presets the options came from.
  final List<ExamPreset> presets;

  /// The saved id of the last exam or preset started.
  final String? lastUsedId;

  SimulacroOption? get selectedOption =>
      options.where((option) => option.id == selectedId).firstOrNull;

  @override
  List<Object?> get props => [options, selectedId, presets, lastUsedId];
}
