import 'package:dart_kit/dart_kit.dart';
import 'package:drift/drift.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../database/exam_draw_codes.dart';
import '../database/exam_feedback_codes.dart';
import '../database/exam_scoring_columns.dart';
import '../database/quiz_database.dart';
import '../models/models.dart';
import 'question_progress_store.dart';

final class DriftQuestionProgressStore implements QuestionProgressStore {
  /// A store of [bankId] in [_database], which [close] closes. Stores that
  /// share the database pass [closeDatabase] instead (see `openDriftStores`).
  DriftQuestionProgressStore(
    this._database, {
    required this.bankId,
    Future<void> Function()? closeDatabase,
  }) : _closeDatabase = closeDatabase ?? _database.close;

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
  final Future<void> Function() _closeDatabase;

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
  Stream<ListPage<QuestionAnswerRecord>> watchAnswerHistory({
    required int limit,
    Set<String>? questionCodes,
  }) {
    final select = _answerHistorySelect(limit);
    if (questionCodes != null) {
      select.where((record) => record.questionCode.isIn(questionCodes));
    }
    return select.watch().map((rows) => _pageOf(rows, limit, _answerFromRow));
  }

  @override
  Future<void> recordAnswer(
    QuestionAnswerRecord answer, {
    ExamAttemptRecord? examAttempt,
  }) {
    return _database.transaction(() async {
      if (examAttempt != null) {
        await _replaceExamAttempt(examAttempt);
      }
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
      // A finished simulacro is no longer in progress (ADR 0009).
      await _deleteExamAttempts(id: result.id);
    });
  }

  @override
  Future<void> saveExamAttempt(ExamAttemptRecord attempt) {
    return _database.transaction(() => _replaceExamAttempt(attempt));
  }

  @override
  Future<ExamAttemptRecord?> loadExamAttempt() => _readExamAttempt();

  @override
  Stream<ExamAttemptRecord?> watchExamAttempt() {
    return _database
        .customSelect(
          'SELECT 1',
          readsFrom: {
            _database.examAttemptRecords,
            _database.examAttemptQuestionRecords,
          },
        )
        .watch()
        .asyncMap((_) => _readExamAttempt());
  }

  @override
  Future<void> discardExamAttempt(int id) {
    return _database.transaction(() => _deleteExamAttempts(id: id));
  }

  /// Deletes this bank's simulacro in progress, or only the one [id].
  Future<void> _deleteExamAttempts({int? id}) async {
    final attempts = _database.examAttemptRecords;
    final ids = _database.selectOnly(attempts)
      ..addColumns([attempts.id])
      ..where(
        attempts.bankId.equals(bankId) &
            (id == null ? const Constant(true) : attempts.id.equals(id)),
      );
    await (_database.delete(
      _database.examAttemptQuestionRecords,
    )..where((question) => question.examAttemptId.isInQuery(ids))).go();
    await (_database.delete(attempts)..where(
          (attempt) =>
              attempt.bankId.equals(bankId) &
              (id == null ? const Constant(true) : attempt.id.equals(id)),
        ))
        .go();
  }

  /// Saves [attempt] in place of this bank's simulacro in progress. Call it
  /// in a transaction.
  Future<void> _replaceExamAttempt(ExamAttemptRecord attempt) async {
    await _deleteExamAttempts();
    await _database
        .into(_database.examAttemptRecords)
        .insert(_examAttemptCompanionFor(bankId, attempt));
    await _database.batch((batch) {
      batch.insertAll(_database.examAttemptQuestionRecords, [
        for (final (position, question) in attempt.questions.indexed)
          ExamAttemptQuestionRecordsCompanion.insert(
            examAttemptId: attempt.id,
            position: position,
            questionCode: question.questionCode,
            section: question.section,
            answerOrder: question.answerOrder
                .map((option) => option.code)
                .join(),
            selectedOption: Value(question.selectedOption?.code),
          ),
      ]);
    });
  }

  Future<ExamAttemptRecord?> _readExamAttempt() async {
    final row =
        await (_database.select(_database.examAttemptRecords)
              ..where((attempt) => attempt.bankId.equals(bankId))
              ..orderBy([
                (attempt) => OrderingTerm(
                  expression: attempt.id,
                  mode: OrderingMode.desc,
                ),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) {
      return null;
    }
    final questionRows =
        await (_database.select(_database.examAttemptQuestionRecords)
              ..where((question) => question.examAttemptId.equals(row.id))
              ..orderBy([
                (question) => OrderingTerm(expression: question.position),
              ]))
            .get();
    if (questionRows.isEmpty) {
      return null;
    }
    return ExamAttemptRecord(
      id: row.id,
      examId: row.examId,
      settings: ExamResultSettings(
        presetName: row.presetName,
        questionCount: row.requestedQuestionCount,
        feedback: examFeedbackFromCode(row.feedback),
        searchText: row.searchText,
        scoring: examScoringFromPoints(
          correct: row.correctPoints,
          incorrect: row.incorrectPoints,
          unanswered: row.unansweredPoints,
        ),
        draw: examDrawFromCode(row.draw),
      ),
      startedAt: row.startedAt,
      updatedAt: row.updatedAt,
      elapsedTime: Duration(milliseconds: row.elapsedMilliseconds),
      currentPosition: row.currentPosition.clamp(0, questionRows.length - 1),
      questions: [
        for (final question in questionRows)
          ExamAttemptQuestionRecord(
            questionCode: question.questionCode,
            section: question.section,
            answerOrder: [
              for (final code in question.answerOrder.split(''))
                QuestionOption.fromCode(code),
            ],
            selectedOption: switch (question.selectedOption) {
              final code? => QuestionOption.fromCode(code),
              null => null,
            },
          ),
      ],
    );
  }

  @override
  Stream<ListPage<ExamResultRecord>> watchExamResults({required int limit}) {
    return _examResultsSelect(limit)
        .watch()
        .map((rows) => _pageOf(rows, limit, _examResultFromRow));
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
      await _deleteExamAttempts();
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
    return _closeDatabase();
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
  final points = examScoringPoints(result.settings.scoring);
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
    presetName: Value(result.settings.presetName),
    requestedQuestionCount: result.settings.questionCount,
    feedback: examFeedbackCode(result.settings.feedback),
    searchText: Value(result.settings.searchText),
    correctPoints: Value(points.correct),
    incorrectPoints: Value(points.incorrect),
    unansweredPoints: Value(points.unanswered),
    draw: Value(examDrawCode(result.settings.draw)),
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

ExamResultRecord _examResultFromRow(ExamResultRow row) {
  return ExamResultRecord(
    id: row.id,
    examId: row.examId,
    settings: ExamResultSettings(
      presetName: row.presetName,
      questionCount: row.requestedQuestionCount,
      feedback: examFeedbackFromCode(row.feedback),
      searchText: row.searchText,
      scoring: examScoringFromPoints(
        correct: row.correctPoints,
        incorrect: row.incorrectPoints,
        unanswered: row.unansweredPoints,
      ),
      draw: examDrawFromCode(row.draw),
    ),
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

/// A page of [limit] records from [rows], which hold one more row when older
/// records exist.
ListPage<T> _pageOf<Row, T>(List<Row> rows, int limit, T Function(Row) map) {
  return ListPage.fromPrefix([for (final row in rows) map(row)], limit: limit);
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

ExamAttemptRecordsCompanion _examAttemptCompanionFor(
  String bankId,
  ExamAttemptRecord attempt,
) {
  final points = examScoringPoints(attempt.settings.scoring);
  return ExamAttemptRecordsCompanion.insert(
    id: Value(attempt.id),
    bankId: bankId,
    examId: attempt.examId,
    presetName: Value(attempt.settings.presetName),
    requestedQuestionCount: attempt.settings.questionCount,
    feedback: examFeedbackCode(attempt.settings.feedback),
    searchText: Value(attempt.settings.searchText),
    correctPoints: Value(points.correct),
    incorrectPoints: Value(points.incorrect),
    unansweredPoints: Value(points.unanswered),
    draw: Value(examDrawCode(attempt.settings.draw)),
    startedAt: attempt.startedAt,
    updatedAt: attempt.updatedAt,
    elapsedMilliseconds: attempt.elapsedTime.inMilliseconds,
    currentPosition: attempt.currentPosition,
  );
}
