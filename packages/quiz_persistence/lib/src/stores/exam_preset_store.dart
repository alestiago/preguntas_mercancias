import 'package:quiz_questions/quiz_questions.dart';

import '../models/models.dart';

/// The simulacro presets of one bank (ADR 0008).
///
/// A store is created with the bank's default presets. The first read copies
/// them into the user's list, so they can be edited and deleted like the
/// user's own. Clearing question progress keeps presets.
///
/// Future-returning operations surface storage failures to their caller.
/// Watch operations surface failures as stream errors. The component that
/// creates a store owns it and must call [close] after all consumers have
/// stopped listening.
abstract interface class ExamPresetStore {
  /// Loads the presets, copying the default ones on the first read.
  Future<ExamPresetList> loadPresets();

  /// Emits the presets on subscription, then every observed change, like
  /// [loadPresets].
  Stream<ExamPresetList> watchPresets();

  /// Saves [preset], replacing the one with its id. A new preset goes last.
  Future<void> savePreset(ExamPreset preset);

  /// Deletes the preset [id]. Does nothing if there is none.
  Future<void> deletePreset(String id);

  /// Puts the default presets back as they were shipped: the deleted ones
  /// go last, the edited ones get their settings back. The user's own
  /// presets stay.
  Future<void> restoreDefaultPresets();

  /// Saves [id] as the exam or preset of the last simulacro started.
  Future<void> setLastUsedId(String id);

  /// Releases resources owned by this store.
  Future<void> close();
}
