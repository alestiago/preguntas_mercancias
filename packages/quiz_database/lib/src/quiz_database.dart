import 'package:drift/drift.dart';

import 'open_database_file.dart';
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

  // A copy of the settings the exam followed (ADR 0008), so editing or
  // deleting a preset doesn't change old results.

  /// The preset's name, or null for the bank's own exam.
  TextColumn get presetName => text().nullable()();

  /// How many questions the settings asked for. The exam may have had fewer.
  IntColumn get requestedQuestionCount => integer()();

  /// `immediate` or `endOfExam`.
  TextColumn get feedback => text()();

  /// The search whose matches the questions were drawn from, or null when
  /// they were drawn from the whole bank.
  TextColumn get searchText => text().nullable()();

  /// Points of each correct, incorrect and unanswered question. Rows from
  /// before version 5 get those of the bank's exam: +1, 0 and 0.
  RealColumn get correctPoints => real().withDefault(const Constant(1.0))();
  RealColumn get incorrectPoints => real().withDefault(const Constant(0.0))();
  RealColumn get unansweredPoints => real().withDefault(const Constant(0.0))();

  /// `balancedBySection`, `unansweredFirst` or `mistakesFirst`.
  TextColumn get draw =>
      text().withDefault(const Constant('balancedBySection'))();

  /// `available` or `hidden`. Rows from before version 6 get `available`:
  /// every simulacro showed the definitions then.
  TextColumn get termDefinitions =>
      text().withDefault(const Constant('available'))();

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

/// The simulacro in progress of a bank, saved with each answer (ADR 0009).
/// A bank has one at most.
@DataClassName('ExamAttemptRow')
class ExamAttemptRecords extends Table {
  /// The session id that its answers carry as `examSessionId`, and its result
  /// will have.
  IntColumn get id => integer()();
  TextColumn get bankId => text()();
  TextColumn get examId => text()();

  // A copy of the settings, as in [ExamResultRecords].
  TextColumn get presetName => text().nullable()();
  IntColumn get requestedQuestionCount => integer()();
  TextColumn get feedback => text()();
  TextColumn get searchText => text().nullable()();

  // As in [ExamResultRecords].
  RealColumn get correctPoints => real().withDefault(const Constant(1.0))();
  RealColumn get incorrectPoints => real().withDefault(const Constant(0.0))();
  RealColumn get unansweredPoints => real().withDefault(const Constant(0.0))();
  TextColumn get draw =>
      text().withDefault(const Constant('balancedBySection'))();
  TextColumn get termDefinitions =>
      text().withDefault(const Constant('available'))();

  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// The time spent answering, without the time paused.
  IntColumn get elapsedMilliseconds => integer()();

  /// The position of the question shown when it was saved.
  IntColumn get currentPosition => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The questions of one [ExamAttemptRecords] row, in the order they are
/// asked.
@DataClassName('ExamAttemptQuestionRow')
class ExamAttemptQuestionRecords extends Table {
  IntColumn get examAttemptId => integer()();
  IntColumn get position => integer()();
  TextColumn get questionCode => text()();
  TextColumn get section => text()();

  /// The options in the order they are shown, such as `CABD`.
  TextColumn get answerOrder => text()();

  /// Null while the question is unanswered.
  TextColumn get selectedOption =>
      text().withLength(min: 1, max: 1).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {examAttemptId, position};
}

/// One simulacro preset of a bank (ADR 0008).
@DataClassName('ExamPresetRow')
class ExamPresetRecords extends Table {
  TextColumn get bankId => text()();

  /// Stored user data: built-in ids come from the bank, the user's own start
  /// with `custom-`.
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get questionCount => integer()();

  /// `immediate` or `endOfExam`.
  TextColumn get feedback => text()();

  // As in [ExamResultRecords]. Presets saved before version 5 score and draw
  // as the bank's exam, and those saved before version 6 show the
  // definitions of terms, as presets do by default.
  RealColumn get correctPoints => real().withDefault(const Constant(1.0))();
  RealColumn get incorrectPoints => real().withDefault(const Constant(0.0))();
  RealColumn get unansweredPoints => real().withDefault(const Constant(0.0))();
  TextColumn get draw =>
      text().withDefault(const Constant('balancedBySection'))();
  TextColumn get termDefinitions =>
      text().withDefault(const Constant('available'))();

  /// Where the preset is shown: smaller first.
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {bankId, id};
}

/// The presets of a bank as a whole. A bank without a row has never read its
/// presets, so its built-in ones haven't been copied yet.
@DataClassName('ExamPresetStateRow')
class ExamPresetStates extends Table {
  TextColumn get bankId => text()();

  /// The exam or preset of the last simulacro started, if any.
  TextColumn get lastUsedId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {bankId};
}

@DriftDatabase(
  tables: [
    QuestionProgressRecords,
    QuestionAttemptRecords,
    ExamResultRecords,
    ExamResultQuestionRecords,
    ExamPresetRecords,
    ExamPresetStates,
    ExamAttemptRecords,
    ExamAttemptQuestionRecords,
  ],
)
final class QuizDatabase extends _$QuizDatabase {
  QuizDatabase(super.executor);

  /// Opens the database file called [name].
  ///
  /// Renaming it makes an app open an empty database, so users lose their
  /// progress. Apps that share a web origin need different names.
  QuizDatabase.named(String name) : super(openDatabaseFile(name));

  @override
  int get schemaVersion => 6;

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
        // Simulacro presets, and results that keep their settings (ADR 0008).
        from2To3: (m, schema) async {
          await m.createTable(schema.examPresetRecords);
          await m.createTable(schema.examPresetStates);
          // Every result saved before followed the bank's exam, from the whole
          // bank, with its results at the end: the only kind there was.
          final results = schema.examResultRecords;
          await m.alterTable(
            TableMigration(
              results,
              newColumns: [
                results.presetName,
                results.requestedQuestionCount,
                results.feedback,
                results.searchText,
              ],
              columnTransformer: {
                results.requestedQuestionCount:
                    results.correctCount +
                    results.incorrectCount +
                    results.unansweredCount,
                results.feedback: const Constant('endOfExam'),
              },
            ),
          );
        },
        // Simulacros in progress (ADR 0009). None were saved before.
        from3To4: (m, schema) async {
          await m.createTable(schema.examAttemptRecords);
          await m.createTable(schema.examAttemptQuestionRecords);
        },
        // Simulacros that score with points and favor some questions. Every
        // preset, result and simulacro in progress saved before scored and
        // drew as the bank's exam, which is what the column defaults say.
        from4To5: (m, schema) async {
          final presets = schema.examPresetRecords;
          await m.addColumn(presets, presets.correctPoints);
          await m.addColumn(presets, presets.incorrectPoints);
          await m.addColumn(presets, presets.unansweredPoints);
          await m.addColumn(presets, presets.draw);
          final results = schema.examResultRecords;
          await m.addColumn(results, results.correctPoints);
          await m.addColumn(results, results.incorrectPoints);
          await m.addColumn(results, results.unansweredPoints);
          await m.addColumn(results, results.draw);
          final attempts = schema.examAttemptRecords;
          await m.addColumn(attempts, attempts.correctPoints);
          await m.addColumn(attempts, attempts.incorrectPoints);
          await m.addColumn(attempts, attempts.unansweredPoints);
          await m.addColumn(attempts, attempts.draw);
        },
        // Simulacros that hide the definitions of terms (ADR 0008). Every
        // preset, result and simulacro in progress saved before showed them,
        // which is what the column default says.
        from5To6: (m, schema) async {
          final presets = schema.examPresetRecords;
          await m.addColumn(presets, presets.termDefinitions);
          final results = schema.examResultRecords;
          await m.addColumn(results, results.termDefinitions);
          final attempts = schema.examAttemptRecords;
          await m.addColumn(attempts, attempts.termDefinitions);
        },
      ),
    );
  }
}
