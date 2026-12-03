import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// An in-memory [ExamPresetStore] with the same contract as
/// `DriftExamPresetStore`: the default presets are copied on the first read,
/// new presets go last, restoring puts the defaults back and keeps the rest.
class FakeExamPresetStore implements ExamPresetStore {
  FakeExamPresetStore({
    Iterable<ExamPreset> defaultPresets = const [],
    this.lastUsedId,
  }) : defaultPresets = List.unmodifiable(defaultPresets);

  /// A store that is closed when the current test ends.
  factory FakeExamPresetStore.closedAfterTest({
    Iterable<ExamPreset> defaultPresets = const [],
    String? lastUsedId,
  }) {
    final store = FakeExamPresetStore(
      defaultPresets: defaultPresets,
      lastUsedId: lastUsedId,
    );
    addTearDown(store.close);
    return store;
  }

  final List<ExamPreset> defaultPresets;

  /// The saved presets, in order, once the defaults were copied.
  List<ExamPreset>? _presets;

  /// The saved id of the last exam or preset started.
  String? lastUsedId;

  /// When set, [loadPresets] and [watchPresets] fail with it.
  Object? loadError;

  /// When set, every write fails with it.
  Object? writeError;

  int closeCallCount = 0;
  final _controller = StreamController<ExamPresetList>.broadcast();

  /// The presets, in order, copying the defaults on first use.
  List<ExamPreset> get presets => _presets ??= [...defaultPresets];

  ExamPresetList get _list =>
      ExamPresetList(presets: presets, lastUsedId: lastUsedId);

  @override
  Future<ExamPresetList> loadPresets() async {
    if (loadError case final error?) {
      throw error;
    }
    return _list;
  }

  @override
  Stream<ExamPresetList> watchPresets() async* {
    if (loadError case final error?) {
      throw error;
    }
    yield _list;
    yield* _controller.stream;
  }

  @override
  Future<void> savePreset(ExamPreset preset) async {
    _checkWrite();
    final index = presets.indexWhere((saved) => saved.id == preset.id);
    if (index == -1) {
      presets.add(preset);
    } else {
      presets[index] = preset;
    }
    _emit();
  }

  @override
  Future<void> deletePreset(String id) async {
    _checkWrite();
    presets.removeWhere((preset) => preset.id == id);
    _emit();
  }

  @override
  Future<void> restoreDefaultPresets() async {
    _checkWrite();
    for (final preset in defaultPresets) {
      final index = presets.indexWhere((saved) => saved.id == preset.id);
      if (index == -1) {
        presets.add(preset);
      } else {
        presets[index] = preset;
      }
    }
    _emit();
  }

  @override
  Future<void> setLastUsedId(String id) async {
    _checkWrite();
    lastUsedId = id;
    _emit();
  }

  void _checkWrite() {
    if (writeError case final error?) {
      throw error;
    }
  }

  void _emit() => _controller.add(_list);

  /// Doesn't wait for the stream to be done: the app may close the store in
  /// a widget test's fake time, and the test closes it again afterwards.
  @override
  Future<void> close() async {
    closeCallCount += 1;
    if (!_controller.isClosed) {
      unawaited(_controller.close());
    }
  }
}
