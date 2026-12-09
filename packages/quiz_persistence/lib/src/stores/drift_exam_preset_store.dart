import 'package:drift/drift.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../database/exam_draw_codes.dart';
import '../database/exam_feedback_codes.dart';
import '../database/exam_scoring_columns.dart';
import '../database/quiz_database.dart';
import '../models/models.dart';
import 'exam_preset_store.dart';

final class DriftExamPresetStore implements ExamPresetStore {
  /// A store of [bankId] in [_database], which [close] closes. Stores that
  /// share the database pass [closeDatabase] instead (see `openDriftStores`).
  DriftExamPresetStore(
    this._database, {
    required this.bankId,
    required Iterable<ExamPreset> defaultPresets,
    Future<void> Function()? closeDatabase,
  }) : defaultPresets = List.unmodifiable(defaultPresets),
       _closeDatabase = closeDatabase ?? _database.close;

  final QuizDatabase _database;
  final Future<void> Function() _closeDatabase;

  /// The bank whose presets this store reads and writes.
  final String bankId;

  /// The presets a new user starts with.
  final List<ExamPreset> defaultPresets;

  Future<void>? _copyingDefaults;

  @override
  Future<ExamPresetList> loadPresets() async {
    await _ensureDefaultsCopied();
    return _readPresets();
  }

  @override
  Stream<ExamPresetList> watchPresets() async* {
    await _ensureDefaultsCopied();
    yield* _database
        .customSelect(
          'SELECT 1',
          readsFrom: {_database.examPresetRecords, _database.examPresetStates},
        )
        .watch()
        .asyncMap((_) => _readPresets());
  }

  @override
  Future<void> savePreset(ExamPreset preset) async {
    await _ensureDefaultsCopied();
    await _database.transaction(() async {
      final existing =
          await (_presetsSelect()..where((row) => row.id.equals(preset.id)))
              .getSingleOrNull();
      await _database
          .into(_database.examPresetRecords)
          .insertOnConflictUpdate(
            _presetCompanionFor(
              preset,
              position: existing?.position ?? await _nextPosition(),
            ),
          );
    });
  }

  @override
  Future<void> deletePreset(String id) async {
    await _ensureDefaultsCopied();
    await (_database.delete(
      _database.examPresetRecords,
    )..where((row) => row.bankId.equals(bankId) & row.id.equals(id))).go();
  }

  @override
  Future<void> restoreDefaultPresets() async {
    await _ensureDefaultsCopied();
    await _database.transaction(() async {
      for (final preset in defaultPresets) {
        final existing =
            await (_presetsSelect()..where((row) => row.id.equals(preset.id)))
                .getSingleOrNull();
        await _database
            .into(_database.examPresetRecords)
            .insertOnConflictUpdate(
              _presetCompanionFor(
                preset,
                position: existing?.position ?? await _nextPosition(),
              ),
            );
      }
    });
  }

  @override
  Future<void> setLastUsedId(String id) async {
    await _ensureDefaultsCopied();
    await (_database.update(_database.examPresetStates)
          ..where((row) => row.bankId.equals(bankId)))
        .write(ExamPresetStatesCompanion(lastUsedId: Value(id)));
  }

  @override
  Future<void> close() => _closeDatabase();

  /// Copies the default presets the first time this bank reads its presets.
  /// The state row records that it happened, so deleted defaults don't come
  /// back on the next launch.
  Future<void> _ensureDefaultsCopied() {
    final copying = _copyingDefaults ??= _copyDefaultsOnce();
    // A failed copy is tried again on the next call.
    copying.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(_copyingDefaults, copying)) {
          _copyingDefaults = null;
        }
      },
    );
    return copying;
  }

  Future<void> _copyDefaultsOnce() {
    return _database.transaction(() async {
      final state = await _stateSelect().getSingleOrNull();
      if (state != null) {
        return;
      }
      await _database
          .into(_database.examPresetStates)
          .insert(ExamPresetStatesCompanion.insert(bankId: bankId));
      for (final (position, preset) in defaultPresets.indexed) {
        await _database
            .into(_database.examPresetRecords)
            .insert(_presetCompanionFor(preset, position: position));
      }
    });
  }

  Future<ExamPresetList> _readPresets() async {
    final rows =
        await (_presetsSelect()..orderBy([
              (row) => OrderingTerm(expression: row.position),
              (row) => OrderingTerm(expression: row.id),
            ]))
            .get();
    final state = await _stateSelect().getSingleOrNull();
    return ExamPresetList(
      presets: rows.map(_presetFromRow),
      lastUsedId: state?.lastUsedId,
    );
  }

  Future<int> _nextPosition() async {
    final presets = _database.examPresetRecords;
    final maxPosition = presets.position.max();
    final row =
        await (_database.selectOnly(presets)
              ..addColumns([maxPosition])
              ..where(presets.bankId.equals(bankId)))
            .getSingle();
    final current = row.read(maxPosition);
    return current == null ? 0 : current + 1;
  }

  SimpleSelectStatement<$ExamPresetRecordsTable, ExamPresetRow>
  _presetsSelect() {
    return _database.select(_database.examPresetRecords)
      ..where((row) => row.bankId.equals(bankId));
  }

  SimpleSelectStatement<$ExamPresetStatesTable, ExamPresetStateRow>
  _stateSelect() {
    return _database.select(_database.examPresetStates)
      ..where((row) => row.bankId.equals(bankId));
  }

  ExamPresetRecordsCompanion _presetCompanionFor(
    ExamPreset preset, {
    required int position,
  }) {
    final points = examScoringPoints(preset.scoring);
    return ExamPresetRecordsCompanion.insert(
      bankId: bankId,
      id: preset.id,
      name: preset.name,
      questionCount: preset.questionCount,
      feedback: examFeedbackCode(preset.feedback),
      correctPoints: Value(points.correct),
      incorrectPoints: Value(points.incorrect),
      unansweredPoints: Value(points.unanswered),
      draw: Value(examDrawCode(preset.draw)),
      position: position,
    );
  }
}

ExamPreset _presetFromRow(ExamPresetRow row) {
  return ExamPreset(
    id: row.id,
    name: row.name,
    questionCount: row.questionCount,
    feedback: examFeedbackFromCode(row.feedback),
    scoring: examScoringFromPoints(
      correct: row.correctPoints,
      incorrect: row.incorrectPoints,
      unanswered: row.unansweredPoints,
    ),
    draw: examDrawFromCode(row.draw),
  );
}
