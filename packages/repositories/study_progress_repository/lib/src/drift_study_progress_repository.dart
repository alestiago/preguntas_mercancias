import 'package:dart_kit/dart_kit.dart';
import 'package:drift/drift.dart';
import 'package:quiz_database/quiz_database.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'question_answer_record.dart';
import 'question_progress.dart';
import 'question_progress_snapshot.dart';
import 'study_progress_repository.dart';

/// [StudyProgressRepository] on the quiz database, its data client.
final class DriftStudyProgressRepository implements StudyProgressRepository {
  /// The progress of [bankId] in [_database]. The repository doesn't own the
  /// database: whoever opened it closes it.
  DriftStudyProgressRepository(this._database, {required this.bankId});

  final QuizDatabase _database;

  /// The question bank whose answers this repository reads, writes and
  /// clears.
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
  Stream<ListPage<QuestionAnswerRecord>> watchAnswerHistory({
    required int limit,
    Set<String>? questionCodes,
  }) {
    final select = _answerHistorySelect(limit);
    if (questionCodes != null) {
      select.where((record) => record.questionCode.isIn(questionCodes));
    }
    return select.watch().map(
      (rows) => ListPage.fromPrefix([
        for (final row in rows) _answerFromRow(row),
      ], limit: limit),
    );
  }

  @override
  Future<void> recordAnswer(QuestionAnswerRecord answer) {
    // Drift runs this inside a transaction already open on the database, as
    // a nested one, so a caller's transaction covers it.
    return _database.transaction(() async {
      await _database
          .into(_database.questionAttemptRecords)
          .insert(_attemptCompanionFor(bankId, answer));

      final previous =
          await (_progressSelect()..where(
                (record) => record.questionCode.equals(answer.questionCode),
              ))
              .getSingleOrNull();
      await _database
          .into(_database.questionProgressRecords)
          .insert(
            _progressCompanionFor(
              bankId,
              QuestionProgress.afterAnswer(
                answer,
                previous: previous == null ? null : _progressFromRow(previous),
              ),
            ),
            mode: InsertMode.insertOrReplace,
          );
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
  Future<void> close() async {}

  SimpleSelectStatement<$QuestionProgressRecordsTable, QuestionProgressRecord>
  _progressSelect() {
    return _database.select(_database.questionProgressRecords)
      ..where((record) => record.bankId.equals(bankId));
  }

  SimpleSelectStatement<$QuestionAttemptRecordsTable, QuestionAttemptRecord>
  _answerHistorySelect(int limit) {
    if (limit < 1) {
      throw RangeError.range(limit, 1, null, 'limit');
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
    examSessionId: Value(answer.examSessionId),
  );
}

QuestionProgressRecordsCompanion _progressCompanionFor(
  String bankId,
  QuestionProgress progress,
) {
  return QuestionProgressRecordsCompanion.insert(
    bankId: bankId,
    questionCode: progress.questionCode,
    section: progress.section,
    lastSelectedOption: progress.lastSelectedOption.code,
    correctOption: progress.correctOption.code,
    lastAnswerWasCorrect: progress.lastAnswerWasCorrect,
    attempts: progress.attempts,
    correctAttempts: progress.correctAttempts,
    incorrectAttempts: progress.incorrectAttempts,
    firstAnsweredAt: progress.firstAnsweredAt,
    lastAnsweredAt: progress.lastAnsweredAt,
  );
}

QuestionProgress _progressFromRow(QuestionProgressRecord row) {
  return QuestionProgress(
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
  );
}

QuestionProgressSnapshot _snapshotFromRows(
  Iterable<QuestionProgressRecord> rows,
) {
  return QuestionProgressSnapshot(
    byQuestionCode: {
      for (final row in rows) row.questionCode: _progressFromRow(row),
    },
  );
}

QuestionAnswerRecord _answerFromRow(QuestionAttemptRecord row) {
  return QuestionAnswerRecord(
    questionCode: row.questionCode,
    section: row.section,
    selectedOption: QuestionOption.fromCode(row.selectedOption),
    correctOption: QuestionOption.fromCode(row.correctOption),
    answeredAt: row.answeredAt,
    examSessionId: row.examSessionId,
  );
}
