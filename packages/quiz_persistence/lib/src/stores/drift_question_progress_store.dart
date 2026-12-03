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
  Future<void> recordExamResult(
    ExamResultRecord result, {
    required List<ExamResultQuestionRecord> questions,
  }) {
    result.checkQuestions(questions);
    return _database.transaction(() async {
      await _database
          .into(_database.examResultRecords)
          .insert(_examResultCompanionFor(bankId, result));
      await _database.batch((batch) {
        batch.insertAll(_database.examResultQuestionRecords, [
          for (final (position, question) in questions.indexed)
            _examResultQuestionCompanionFor(result.id, position, question),
        ]);
      });
    });
  }

  @override
  Future<ExamResultHistoryPage> loadExamResults({required int limit}) async {
    final rows = await _examResultsSelect(limit).get();
    return _examResultHistoryPageFromRows(rows, limit);
  }

  @override
  Stream<ExamResultHistoryPage> watchExamResults({required int limit}) {
    return _examResultsSelect(limit)
        .watch()
        .map((rows) => _examResultHistoryPageFromRows(rows, limit));
  }

  @override
  Future<Map<int, ExamResultRecord>> loadExamResultsByIds(
    Iterable<int> ids,
  ) async {
    final idSet = ids.toSet();
    if (idSet.isEmpty) {
      return const {};
    }
    final rows =
        await (_database.select(_database.examResultRecords)..where(
              (result) => result.bankId.equals(bankId) & result.id.isIn(idSet),
            ))
            .get();
    return {for (final row in rows) row.id: _examResultFromRow(row)};
  }

  @override
  Future<List<ExamResultQuestionRecord>> loadExamResultQuestions(
    int examResultId,
  ) async {
    final questions = _database.examResultQuestionRecords;
    final results = _database.examResultRecords;
    final query =
        _database.select(questions).join([
            innerJoin(results, results.id.equalsExp(questions.examResultId)),
          ])
          ..where(
            questions.examResultId.equals(examResultId) &
                results.bankId.equals(bankId),
          )
          ..orderBy([OrderingTerm(expression: questions.position)]);
    final rows = await query.get();
    return [
      for (final row in rows)
        _examResultQuestionFromRow(row.readTable(questions)),
    ];
  }

  @override
  Future<void> clear() {
    return _database.transaction(() async {
      final results = _database.examResultRecords;
      await (_database.delete(_database.examResultQuestionRecords)..where(
            (question) => question.examResultId.isInQuery(
              _database.selectOnly(results)
                ..addColumns([results.id])
                ..where(results.bankId.equals(bankId)),
            ),
          ))
          .go();
      await (_database.delete(
        results,
      )..where((result) => result.bankId.equals(bankId))).go();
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

  SimpleSelectStatement<$ExamResultRecordsTable, ExamResultRow>
  _examResultsSelect(int limit) {
    if (limit < 1) {
      throw RangeError.range(limit, 1, null, 'limit');
    }

    return _database.select(_database.examResultRecords)
      ..where((result) => result.bankId.equals(bankId))
      ..orderBy([
        (result) => OrderingTerm(
          expression: result.finishedAt,
          mode: OrderingMode.desc,
        ),
        (result) =>
            OrderingTerm(expression: result.id, mode: OrderingMode.desc),
      ])
      // One extra row tells whether older results exist.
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

ExamResultRecordsCompanion _examResultCompanionFor(
  String bankId,
  ExamResultRecord result,
) {
  return ExamResultRecordsCompanion.insert(
    id: Value(result.id),
    bankId: bankId,
    examId: result.examId,
    startedAt: result.startedAt,
    finishedAt: result.finishedAt,
    elapsedMilliseconds: result.elapsedTime.inMilliseconds,
    correctCount: result.correctCount,
    incorrectCount: result.incorrectCount,
    unansweredCount: result.unansweredCount,
    scoreRatio: result.scoreRatio,
    passed: Value(result.passed),
  );
}

ExamResultQuestionRecordsCompanion _examResultQuestionCompanionFor(
  int examResultId,
  int position,
  ExamResultQuestionRecord question,
) {
  return ExamResultQuestionRecordsCompanion.insert(
    examResultId: examResultId,
    position: position,
    questionCode: question.questionCode,
    section: question.section,
    selectedOption: Value(question.selectedOption?.code),
    correctOption: question.correctOption.code,
  );
}

ExamResultHistoryPage _examResultHistoryPageFromRows(
  List<ExamResultRow> rows,
  int limit,
) {
  return ExamResultHistoryPage(
    hasMore: rows.length > limit,
    results: rows.take(limit).map(_examResultFromRow),
  );
}

ExamResultRecord _examResultFromRow(ExamResultRow row) {
  return ExamResultRecord(
    id: row.id,
    examId: row.examId,
    startedAt: row.startedAt,
    finishedAt: row.finishedAt,
    elapsedTime: Duration(milliseconds: row.elapsedMilliseconds),
    correctCount: row.correctCount,
    incorrectCount: row.incorrectCount,
    unansweredCount: row.unansweredCount,
    scoreRatio: row.scoreRatio,
    passed: row.passed,
  );
}

ExamResultQuestionRecord _examResultQuestionFromRow(ExamResultQuestionRow row) {
  final selectedOption = row.selectedOption;
  return ExamResultQuestionRecord(
    questionCode: row.questionCode,
    section: row.section,
    selectedOption: selectedOption == null
        ? null
        : QuestionOption.fromCode(selectedOption),
    correctOption: QuestionOption.fromCode(row.correctOption),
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
            examSessionId: row.examSessionId,
          ),
        ),
  );
}
