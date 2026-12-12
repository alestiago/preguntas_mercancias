import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_database/quiz_database.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;

// Schema dumps live in drift_schemas/quiz_database/ and the helpers in
// generated/ are built from them by tool/regen.sh. See ADR 0004.
//
// These tests check the rows a migration keeps and the defaults it sets.
// Reading them into models is the stores' job, tested in their packages.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const versions = GeneratedHelper.versions;
  final latestVersion = versions.last;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('the schema version is the latest dumped one', () {
    final database = QuizDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    expect(database.schemaVersion, latestVersion);
  });

  test('a new database matches the latest schema dump', () async {
    final database = QuizDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, latestVersion);
  });

  group('upgrades to the latest schema', () {
    for (final fromVersion in versions.where((v) => v != latestVersion)) {
      test('from version $fromVersion', () async {
        final schema = await verifier.schemaAt(fromVersion);
        final database = QuizDatabase(schema.newConnection());
        addTearDown(database.close);

        await verifier.migrateAndValidate(database, latestVersion);
      });
    }
  });

  test('keeps attempts and progress when upgrading from version 1', () async {
    final answeredAt = DateTime(2026, 8, 1, 10);
    // Version 1 stores times as seconds since epoch.
    final answeredAtSeconds = answeredAt.millisecondsSinceEpoch ~/ 1000;
    final schema = await verifier.schemaAt(1);
    final oldDatabase = v1.DatabaseAtV1(schema.newConnection());
    await oldDatabase
        .into(oldDatabase.questionAttemptRecords)
        .insert(
          v1.QuestionAttemptRecordsCompanion.insert(
            bankId: 'bank',
            questionCode: '1A01001',
            section: '1A',
            selectedOption: 'C',
            correctOption: 'B',
            isCorrect: 0,
            answeredAt: answeredAtSeconds,
          ),
        );
    await oldDatabase
        .into(oldDatabase.questionProgressRecords)
        .insert(
          v1.QuestionProgressRecordsCompanion.insert(
            bankId: 'bank',
            questionCode: '1A01001',
            section: '1A',
            lastSelectedOption: 'C',
            correctOption: 'B',
            lastAnswerWasCorrect: 0,
            attempts: 1,
            correctAttempts: 0,
            incorrectAttempts: 1,
            firstAnsweredAt: answeredAtSeconds,
            lastAnsweredAt: answeredAtSeconds,
          ),
        );
    await oldDatabase.close();

    final database = QuizDatabase(schema.newConnection());
    await verifier.migrateAndValidate(database, latestVersion);
    addTearDown(database.close);

    final attempt = await database
        .select(database.questionAttemptRecords)
        .getSingle();
    expect(attempt.bankId, 'bank');
    expect(attempt.questionCode, '1A01001');
    expect(attempt.section, '1A');
    expect(attempt.selectedOption, 'C');
    expect(attempt.correctOption, 'B');
    expect(attempt.isCorrect, isFalse);
    expect(attempt.answeredAt, answeredAt);
    expect(attempt.examSessionId, isNull);
    final progress = await database
        .select(database.questionProgressRecords)
        .getSingle();
    expect(progress.attempts, 1);
    expect(progress.incorrectAttempts, 1);
    expect(progress.lastAnswerWasCorrect, isFalse);
    expect(progress.lastAnsweredAt, answeredAt);
    expect(await database.select(database.examResultRecords).get(), isEmpty);
  });

  test(
    'keeps exam results as official exams when upgrading from version 2',
    () async {
      final startedAt = DateTime(2026, 12, 2, 18);
      final finishedAt = DateTime(2026, 12, 2, 18, 24);
      final schema = await verifier.schemaAt(2);
      final oldDatabase = v2.DatabaseAtV2(schema.newConnection());
      await oldDatabase
          .into(oldDatabase.examResultRecords)
          .insert(
            v2.ExamResultRecordsCompanion.insert(
              id: const Value(1),
              bankId: 'bank',
              examId: 'simulacro',
              // Version 2 stores times as seconds since epoch.
              startedAt: startedAt.millisecondsSinceEpoch ~/ 1000,
              finishedAt: finishedAt.millisecondsSinceEpoch ~/ 1000,
              elapsedMilliseconds: 24 * 60 * 1000,
              correctCount: 1,
              incorrectCount: 0,
              unansweredCount: 1,
              scoreRatio: 0.5,
            ),
          );
      await oldDatabase
          .into(oldDatabase.examResultQuestionRecords)
          .insert(
            v2.ExamResultQuestionRecordsCompanion.insert(
              examResultId: 1,
              position: 0,
              questionCode: '1A01001',
              section: '1A',
              selectedOption: const Value('B'),
              correctOption: 'B',
            ),
          );
      await oldDatabase
          .into(oldDatabase.examResultQuestionRecords)
          .insert(
            v2.ExamResultQuestionRecordsCompanion.insert(
              examResultId: 1,
              position: 1,
              questionCode: '1B01001',
              section: '1B',
              correctOption: 'C',
            ),
          );
      await oldDatabase.close();

      final database = QuizDatabase(schema.newConnection());
      await verifier.migrateAndValidate(database, latestVersion);
      addTearDown(database.close);

      final result = await database
          .select(database.examResultRecords)
          .getSingle();
      expect(result.examId, 'simulacro');
      expect(result.finishedAt, finishedAt);
      expect(result.scoreRatio, 0.5);
      // An official exam of the questions it had, with results at the end.
      expect(result.presetName, isNull);
      expect(result.searchText, isNull);
      expect(result.requestedQuestionCount, 2);
      expect(examFeedbackFromCode(result.feedback), const EndOfExamFeedback());
      expect(
        await database.select(database.examResultQuestionRecords).get(),
        hasLength(2),
      );
    },
  );

  test('starts without presets when upgrading from version 2', () async {
    final schema = await verifier.schemaAt(2);
    final database = QuizDatabase(schema.newConnection());
    await verifier.migrateAndValidate(database, latestVersion);
    addTearDown(database.close);

    // No state for the bank: it never read its presets, so the store copies
    // the bank's defaults on the first read.
    expect(await database.select(database.examPresetStates).get(), isEmpty);
    expect(await database.select(database.examPresetRecords).get(), isEmpty);
  });
  test('keeps presets, results and simulacros in progress when upgrading from '
      'version 4, scoring and drawing as the bank\'s exam', () async {
    final startedAt = DateTime(2026, 12, 8, 18);
    // Version 4 stores times as seconds since epoch.
    int seconds(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;
    final schema = await verifier.schemaAt(4);
    final oldDatabase = v4.DatabaseAtV4(schema.newConnection());
    await oldDatabase
        .into(oldDatabase.examPresetStates)
        .insert(v4.ExamPresetStatesCompanion.insert(bankId: 'bank'));
    await oldDatabase
        .into(oldDatabase.examPresetRecords)
        .insert(
          v4.ExamPresetRecordsCompanion.insert(
            bankId: 'bank',
            id: 'custom-1',
            name: 'Mío',
            questionCount: 20,
            feedback: 'immediate',
            position: 0,
          ),
        );
    await oldDatabase
        .into(oldDatabase.examResultRecords)
        .insert(
          v4.ExamResultRecordsCompanion.insert(
            id: const Value(1),
            bankId: 'bank',
            examId: 'custom-1',
            startedAt: seconds(startedAt),
            finishedAt: seconds(startedAt.add(const Duration(minutes: 5))),
            elapsedMilliseconds: 5 * 60 * 1000,
            correctCount: 1,
            incorrectCount: 1,
            unansweredCount: 0,
            scoreRatio: 0.5,
            presetName: const Value('Mío'),
            requestedQuestionCount: 20,
            feedback: 'immediate',
          ),
        );
    await oldDatabase
        .into(oldDatabase.examAttemptRecords)
        .insert(
          v4.ExamAttemptRecordsCompanion.insert(
            id: const Value(2),
            bankId: 'bank',
            examId: 'simulacro',
            requestedQuestionCount: 30,
            feedback: 'endOfExam',
            startedAt: seconds(startedAt),
            updatedAt: seconds(startedAt),
            elapsedMilliseconds: 0,
            currentPosition: 0,
          ),
        );
    await oldDatabase
        .into(oldDatabase.examAttemptQuestionRecords)
        .insert(
          v4.ExamAttemptQuestionRecordsCompanion.insert(
            examAttemptId: 2,
            position: 0,
            questionCode: '1A01001',
            section: '1A',
            answerOrder: 'ABCD',
          ),
        );
    await oldDatabase.close();

    final database = QuizDatabase(schema.newConnection());
    await verifier.migrateAndValidate(database, latestVersion);
    addTearDown(database.close);

    ExamScoring scoringOf(double correct, double incorrect, double blank) =>
        examScoringFromPoints(
          correct: correct,
          incorrect: incorrect,
          unanswered: blank,
        );

    final preset = await database
        .select(database.examPresetRecords)
        .getSingle();
    expect(preset.id, 'custom-1');
    expect(preset.name, 'Mío');
    expect(preset.questionCount, 20);
    expect(
      examFeedbackFromCode(preset.feedback),
      const ImmediateExamFeedback(),
    );
    expect(
      scoringOf(
        preset.correctPoints,
        preset.incorrectPoints,
        preset.unansweredPoints,
      ),
      const PointsExamScoring(),
    );
    expect(examDrawFromCode(preset.draw), const BalancedBySectionExamDraw());
    final result = await database
        .select(database.examResultRecords)
        .getSingle();
    expect(result.presetName, 'Mío');
    expect(result.requestedQuestionCount, 20);
    expect(
      examFeedbackFromCode(result.feedback),
      const ImmediateExamFeedback(),
    );
    expect(
      scoringOf(
        result.correctPoints,
        result.incorrectPoints,
        result.unansweredPoints,
      ),
      const PointsExamScoring(),
    );
    expect(examDrawFromCode(result.draw), const BalancedBySectionExamDraw());
    final attempt = await database
        .select(database.examAttemptRecords)
        .getSingle();
    expect(
      scoringOf(
        attempt.correctPoints,
        attempt.incorrectPoints,
        attempt.unansweredPoints,
      ),
      const PointsExamScoring(),
    );
    expect(examDrawFromCode(attempt.draw), const BalancedBySectionExamDraw());
  });

  test('keeps presets, results and simulacros in progress when upgrading from '
      'version 5, showing the definitions of terms', () async {
    final startedAt = DateTime(2026, 12, 12, 18);
    // Version 5 stores times as seconds since epoch.
    int seconds(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;
    final schema = await verifier.schemaAt(5);
    final oldDatabase = v5.DatabaseAtV5(schema.newConnection());
    await oldDatabase
        .into(oldDatabase.examPresetRecords)
        .insert(
          v5.ExamPresetRecordsCompanion.insert(
            bankId: 'bank',
            id: 'custom-1',
            name: 'Mío',
            questionCount: 20,
            feedback: 'immediate',
            draw: const Value('mistakesFirst'),
            position: 0,
          ),
        );
    await oldDatabase
        .into(oldDatabase.examResultRecords)
        .insert(
          v5.ExamResultRecordsCompanion.insert(
            id: const Value(1),
            bankId: 'bank',
            examId: 'simulacro',
            startedAt: seconds(startedAt),
            finishedAt: seconds(startedAt.add(const Duration(minutes: 5))),
            elapsedMilliseconds: 5 * 60 * 1000,
            correctCount: 1,
            incorrectCount: 1,
            unansweredCount: 0,
            scoreRatio: 0.5,
            requestedQuestionCount: 30,
            feedback: 'endOfExam',
          ),
        );
    await oldDatabase
        .into(oldDatabase.examAttemptRecords)
        .insert(
          v5.ExamAttemptRecordsCompanion.insert(
            id: const Value(2),
            bankId: 'bank',
            examId: 'simulacro',
            requestedQuestionCount: 30,
            feedback: 'endOfExam',
            startedAt: seconds(startedAt),
            updatedAt: seconds(startedAt),
            elapsedMilliseconds: 0,
            currentPosition: 0,
          ),
        );
    await oldDatabase.close();

    final database = QuizDatabase(schema.newConnection());
    await verifier.migrateAndValidate(database, latestVersion);
    addTearDown(database.close);

    // Every simulacro showed the definitions before version 6, also the
    // bank's exam: those in progress continue as they started (ADR 0009).
    final preset = await database
        .select(database.examPresetRecords)
        .getSingle();
    expect(preset.name, 'Mío');
    expect(examDrawFromCode(preset.draw), const MistakesFirstExamDraw());
    expect(
      examTermDefinitionsFromCode(preset.termDefinitions),
      const AvailableExamTermDefinitions(),
    );
    final result = await database
        .select(database.examResultRecords)
        .getSingle();
    expect(result.requestedQuestionCount, 30);
    expect(
      examTermDefinitionsFromCode(result.termDefinitions),
      const AvailableExamTermDefinitions(),
    );
    final attempt = await database
        .select(database.examAttemptRecords)
        .getSingle();
    expect(attempt.examId, 'simulacro');
    expect(
      examTermDefinitionsFromCode(attempt.termDefinitions),
      const AvailableExamTermDefinitions(),
    );
  });
}
