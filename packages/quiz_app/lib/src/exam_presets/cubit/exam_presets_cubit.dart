import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_persistence/quiz_persistence.dart';

/// Watches the simulacro presets, and restores the default ones.
final class ExamPresetsCubit extends Cubit<AsyncState<ExamPresetList>> {
  ExamPresetsCubit({required this.examPresetStore})
    : super(const AsyncState.loading());

  final ExamPresetStore examPresetStore;
  StreamSubscription<ExamPresetList>? _subscription;

  /// Starts watching the presets, again after a failure.
  void watch() {
    unawaited(_subscription?.cancel());
    if (state is! AsyncLoading<ExamPresetList>) {
      emit(const AsyncState.loading());
    }
    _subscription = examPresetStore.watchPresets().listen(
      (list) => emit(AsyncState.data(list)),
      onError: (Object error, StackTrace stackTrace) {
        addError(error, stackTrace);
        emit(AsyncState.failure(error));
      },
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

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
