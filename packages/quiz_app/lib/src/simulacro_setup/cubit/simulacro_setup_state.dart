part of 'simulacro_setup_cubit.dart';

@immutable
sealed class SimulacroSetupState extends Equatable {
  const SimulacroSetupState();

  @override
  List<Object?> get props => const [];
}

final class SimulacroSetupLoading extends SimulacroSetupState {
  const SimulacroSetupLoading();
}

final class SimulacroSetupFailure extends SimulacroSetupState {
  const SimulacroSetupFailure(this.error);

  final Object error;

  @override
  List<Object?> get props => [error];
}

final class SimulacroSetupReady extends SimulacroSetupState {
  SimulacroSetupReady({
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
