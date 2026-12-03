import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'quiz_database.steps.dart';

part 'quiz_database.g.dart';

class QuestionProgressRecords extends Table {
  TextColumn get bankId => text()();
  TextColumn get questionCode => text()();
  TextColumn get section => text()();
  TextColumn get lastSelectedOption => text().withLength(min: 1, max: 1)();
  TextColumn get correctOption => text().withLength(min: 1, max: 1)();
  BoolColumn get lastAnswerWasCorrect => boolean()();
  IntColumn get attempts => integer()();
  IntColumn get correctAttempts => integer()();
  IntColumn get incorrectAttempts => integer()();
  DateTimeColumn get firstAnsweredAt => dateTime()();
  DateTimeColumn get lastAnsweredAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {bankId, questionCode};
}

class QuestionAttemptRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get bankId => text()();
  TextColumn get questionCode => text()();
  TextColumn get section => text()();
  TextColumn get selectedOption => text().withLength(min: 1, max: 1)();
  TextColumn get correctOption => text().withLength(min: 1, max: 1)();
  BoolColumn get isCorrect => boolean()();
  DateTimeColumn get answeredAt => dateTime()();

  /// The simulacro this answer was given in, or null outside one. It may name
  /// no [ExamResultRecords] row: abandoned simulacros are not saved.
  IntColumn get examSessionId => integer().nullable()();
}

/// One finished simulacro. Its score is frozen as it was shown.
@DataClassName('ExamResultRow')
class ExamResultRecords extends Table {
  /// The session id: the start time in microseconds since epoch.
  IntColumn get id => integer()();
  TextColumn get bankId => text()();
  TextColumn get examId => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime()();
  IntColumn get elapsedMilliseconds => integer()();
  IntColumn get correctCount => integer()();
  IntColumn get incorrectCount => integer()();
  IntColumn get unansweredCount => integer()();
  RealColumn get scoreRatio => real()();

  /// Null until exams have a passing criterion (plans/EXAM_HISTORY_PLAN.md).
  BoolColumn get passed => boolean().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The questions of one [ExamResultRecords] row, in the order they were asked.
@DataClassName('ExamResultQuestionRow')
class ExamResultQuestionRecords extends Table {
  /// The [ExamResultRecords] id. Not declared with `references`: SQLite does
  /// not enforce it without `PRAGMA foreign_keys`, and the store deletes
  /// questions before their result.
  IntColumn get examResultId => integer()();
  IntColumn get position => integer()();
  TextColumn get questionCode => text()();
  TextColumn get section => text()();

  /// Null when the question was left unanswered.
  TextColumn get selectedOption =>
      text().withLength(min: 1, max: 1).nullable()();
  TextColumn get correctOption => text().withLength(min: 1, max: 1)();

  @override
  Set<Column<Object>> get primaryKey => {examResultId, position};
}

@DriftDatabase(
  tables: [
    QuestionProgressRecords,
    QuestionAttemptRecords,
    ExamResultRecords,
    ExamResultQuestionRecords,
  ],
)
final class QuizDatabase extends _$QuizDatabase {
  QuizDatabase(super.executor);

  /// Opens the database file called [name].
  ///
  /// Renaming it makes an app open an empty database, so users lose their
  /// progress. Apps that share a web origin need different names.
  QuizDatabase.named(String name)
    : super(
        driftDatabase(
          name: name,
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  @override
  int get schemaVersion => 2;

  /// Forward migrations from every released version (ADR 0004). Each step is
  /// tested in test/drift/quiz_database/migration_test.dart.
  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onUpgrade: stepByStep(
        // Saved simulacros (plans/EXAM_HISTORY_PLAN.md, H01).
        from1To2: (m, schema) async {
          await m.createTable(schema.examResultRecords);
          await m.createTable(schema.examResultQuestionRecords);
          await m.addColumn(
            schema.questionAttemptRecords,
            schema.questionAttemptRecords.examSessionId,
          );
        },
      ),
    );
  }
}
