import 'dart:async';

import 'package:exam_preset_repository/exam_preset_repository.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// An in-memory [ExamPresetRepository] with the same contract as
/// `DriftExamPresetRepository`: the default presets are copied on the first read,
/// new presets go last, restoring puts the defaults back and keeps the rest.
class FakeExamPresetRepository implements ExamPresetRepository {
  FakeExamPresetRepository({
    Iterable<ExamPreset> defaultPresets = const [],
    this._lastUsedId,
  }) : defaultPresets = List.unmodifiable(defaultPresets);

  /// A repository that is closed when the current test ends.
  factory FakeExamPresetRepository.closedAfterTest({
    Iterable<ExamPreset> defaultPresets = const [],
    String? lastUsedId,
  }) {
    final repository = FakeExamPresetRepository(
      defaultPresets: defaultPresets,
      lastUsedId: lastUsedId,
    );
    addTearDown(repository.close);
    return repository;
  }

  final List<ExamPreset> defaultPresets;

  /// The saved presets, in order, once the defaults were copied.
  List<ExamPreset>? _presets;

  /// The saved id of the last exam or preset started. Tests may set it,
  /// which also tells the watchers.
  String? get lastUsedId => _lastUsedId;
  set lastUsedId(String? id) {
    _lastUsedId = id;
    _emit();
  }

  String? _lastUsedId;

  /// When set, [loadPresets] and [watchPresets] fail with it.
  Object? loadError;

  /// When set, every write fails with it.
  Object? writeError;

  int closeCallCount = 0;

  /// The list after each change, made on first use like [presets].
  late final WatchedValue<ExamPresetList> _list = WatchedValue(_currentList);

  /// The presets, in order, copying the defaults on first use.
  List<ExamPreset> get presets => _presets ??= [...defaultPresets];

  ExamPresetList get _currentList =>
      ExamPresetList(presets: presets, lastUsedId: lastUsedId);

  @override
  Future<ExamPresetList> loadPresets() async {
    if (loadError case final error?) {
      throw error;
    }
    return _currentList;
  }

  @override
  Stream<ExamPresetList> watchPresets() {
    if (loadError case final error?) {
      return Stream.error(error);
    }
    return _list.watch();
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
  }

  void _checkWrite() {
    if (writeError case final error?) {
      throw error;
    }
  }

  void _emit() => _list.value = _currentList;

  /// Doesn't wait for the stream to be done: the app may close the store in
  /// a widget test's fake time, and the test closes it again afterwards.
  @override
  Future<void> close() async {
    closeCallCount += 1;
    unawaited(_list.close());
  }
}
