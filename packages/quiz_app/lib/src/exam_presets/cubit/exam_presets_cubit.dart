import 'package:bloc/bloc.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_persistence/quiz_persistence.dart';

import '../../shared/state/stream_watching.dart';

/// Watches the simulacro presets, and restores the default ones.
final class ExamPresetsCubit extends Cubit<AsyncState<ExamPresetList>>
    with StreamWatching {
  ExamPresetsCubit({required this.examPresetStore})
    : super(const AsyncState.loading());

  final ExamPresetStore examPresetStore;

  /// Starts watching the presets, again after a failure.
  void watch() {
    if (state is! AsyncLoading<ExamPresetList>) {
      emit(const AsyncState.loading());
    }
    listenTo(
      examPresetStore.watchPresets(),
      onData: (list) => emit(AsyncState.data(list)),
      onError: (error) => emit(AsyncState.failure(error)),
    );
  }

  /// Puts the default presets back. Returns whether it worked.
  Future<bool> restoreDefaults() async {
    try {
      await examPresetStore.restoreDefaultPresets();
      return true;
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      return false;
    }
  }
}
