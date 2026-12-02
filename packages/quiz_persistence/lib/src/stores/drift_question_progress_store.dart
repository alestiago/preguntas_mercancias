import 'package:drift/drift.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../database/quiz_database.dart';
import '../models/models.dart';
import 'question_progress_store.dart';

final class DriftQuestionProgressStore implements QuestionProgressStore {
  DriftQuestionProgressStore(this._database, {required this.bankId});

  factory DriftQuestionProgressStore.open({
    required String databaseName,
    required String bankId,
  }) {
    return DriftQuestionProgressStore(
      QuizDatabase.named(databaseName),
      bankId: bankId,
    );
  }

  final QuizDatabase _database;

  /// The question bank whose answers this store reads, writes and clears.
  final String bankId;

  @override
  Future<QuestionProgressSnapshot> loadSnapshot() async {
    final rows = await _progressSelect().get();
    return _snapshotFromRows(rows);
  }

  @override
  Stream<QuestionProgressSnapshot> watchSnapshot() {
    return _progressSelect().watch().map(_snapshotFromRows);
  }

  @override
  Future<QuestionAnswerHistoryPage> loadAnswerHistory({
    required int limit,
  }) async {
    final rows = await _answerHistorySelect(limit).get();
    return _answerHistoryPageFromRows(rows, limit);
  }

  @override
  Stream<QuestionAnswerHistoryPage> watchAnswerHistory({required int limit}) {
    return _answerHistorySelect(limit)
        .watch()
        .map((rows) => _answerHistoryPageFromRows(rows, limit));
  }

  @override
  Future<void> recordAnswer(QuestionAnswerRecord answer) {
    return _database.transaction(() async {
      await _database
          .into(_database.questionAttemptRecords)
          .insert(_attemptCompanionFor(bankId, answer));

      final existing =
          await (_progressSelect()..where(
                (record) => record.questionCode.equals(answer.questionCode),
              ))
              .getSingleOrNull();

      if (existing == null) {
        await _database
            .into(_database.questionProgressRecords)
            .insert(_newProgressCompanionFor(bankId, answer));
        return;
      }

      await (_database.update(_database.questionProgressRecords)..where(
            (record) =>
                record.bankId.equals(bankId) &
                record.questionCode.equals(answer.questionCode),
          ))
          .write(_updatedProgressCompanionFor(existing, answer));
    });
  }

  @override
  Future<void> clear() {
    return _database.transaction(() async {
      await (_database.delete(
        _database.questionAttemptRecords,
      )..where((record) => record.bankId.equals(bankId))).go();
      await (_database.delete(
        _database.questionProgressRecords,
      )..where((record) => record.bankId.equals(bankId))).go();
    });
  }

  @override
  Future<void> close() {
    return _database.close();
  }

  SimpleSelectStatement<$QuestionProgressRecordsTable, QuestionProgressRecord>
  _progressSelect() {
    return _database.select(_database.questionProgressRecords)
      ..where((record) => record.bankId.equals(bankId));
  }

  SimpleSelectStatement<$QuestionAttemptRecordsTable, QuestionAttemptRecord>
  _answerHistorySelect(int limit) {
    if (limit <= 0) {
      throw ArgumentError.value(limit, 'limit', 'must be greater than zero');
    }

    return _database.select(_database.questionAttemptRecords)
      ..where((record) => record.bankId.equals(bankId))
      ..orderBy([
        (record) => OrderingTerm(
          expression: record.answeredAt,
          mode: OrderingMode.desc,
        ),
        (record) =>
            OrderingTerm(expression: record.id, mode: OrderingMode.desc),
      ])
      // The extra row determines whether an older prefix is available without
      // materializing the complete history.
      ..limit(limit + 1);
  }
}

QuestionAttemptRecordsCompanion _attemptCompanionFor(
  String bankId,
  QuestionAnswerRecord answer,
) {
  return QuestionAttemptRecordsCompanion.insert(
    bankId: bankId,
    questionCode: answer.questionCode,
    section: answer.section,
    selectedOption: answer.selectedOption.code,
    correctOption: answer.correctOption.code,
    isCorrect: answer.isCorrect,
    answeredAt: answer.answeredAt,
  );
}

QuestionProgressRecordsCompanion _newProgressCompanionFor(
  String bankId,
  QuestionAnswerRecord answer,
) {
  return QuestionProgressRecordsCompanion.insert(
    bankId: bankId,
    questionCode: answer.questionCode,
    section: answer.section,
    lastSelectedOption: answer.selectedOption.code,
    correctOption: answer.correctOption.code,
    lastAnswerWasCorrect: answer.isCorrect,
    attempts: 1,
    correctAttempts: answer.isCorrect ? 1 : 0,
    incorrectAttempts: answer.isCorrect ? 0 : 1,
    firstAnsweredAt: answer.answeredAt,
    lastAnsweredAt: answer.answeredAt,
  );
}

QuestionProgressRecordsCompanion _updatedProgressCompanionFor(
  QuestionProgressRecord existing,
  QuestionAnswerRecord answer,
) {
  return QuestionProgressRecordsCompanion(
    section: Value(answer.section),
    lastSelectedOption: Value(answer.selectedOption.code),
    correctOption: Value(answer.correctOption.code),
    lastAnswerWasCorrect: Value(answer.isCorrect),
    attempts: Value(existing.attempts + 1),
    correctAttempts: Value(
      existing.correctAttempts + (answer.isCorrect ? 1 : 0),
    ),
    incorrectAttempts: Value(
      existing.incorrectAttempts + (answer.isCorrect ? 0 : 1),
    ),
    lastAnsweredAt: Value(answer.answeredAt),
  );
}

QuestionProgressSnapshot _snapshotFromRows(
  Iterable<QuestionProgressRecord> rows,
) {
  return QuestionProgressSnapshot(
    byQuestionCode: {
      for (final row in rows)
        row.questionCode: QuestionProgress(
          questionCode: row.questionCode,
          section: row.section,
          lastSelectedOption: QuestionOption.fromCode(row.lastSelectedOption),
          correctOption: QuestionOption.fromCode(row.correctOption),
          lastAnswerWasCorrect: row.lastAnswerWasCorrect,
          attempts: row.attempts,
          correctAttempts: row.correctAttempts,
          incorrectAttempts: row.incorrectAttempts,
          firstAnsweredAt: row.firstAnsweredAt,
          lastAnsweredAt: row.lastAnsweredAt,
        ),
    },
  );
}

QuestionAnswerHistoryPage _answerHistoryPageFromRows(
  List<QuestionAttemptRecord> rows,
  int limit,
) {
  return QuestionAnswerHistoryPage(
    hasMore: rows.length > limit,
    answers: rows
        .take(limit)
        .map(
          (row) => QuestionAnswerRecord(
            questionCode: row.questionCode,
            section: row.section,
            selectedOption: QuestionOption.fromCode(row.selectedOption),
            correctOption: QuestionOption.fromCode(row.correctOption),
            answeredAt: row.answeredAt,
          ),
        ),
  );
}
