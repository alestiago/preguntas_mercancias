import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_persistence/src/database/quiz_database.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v4.dart' as v4;

// Schema dumps live in drift_schemas/quiz_database/ and the helpers in
// generated/ are built from them by tool/regen.sh. See ADR 0004.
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
    final store = DriftQuestionProgressStore(database, bankId: 'bank');
    addTearDown(store.close);

    final history = await store.watchAnswerHistory(limit: 10).first;
    expect(history.items, [
      QuestionAnswerRecord(
        questionCode: '1A01001',
        section: '1A',
        selectedOption: QuestionOption.c,
        correctOption: QuestionOption.b,
        answeredAt: answeredAt,
      ),
    ]);
    final progress = (await store.loadSnapshot()).progressFor('1A01001')!;
    expect(progress.attempts, 1);
    expect(progress.incorrectAttempts, 1);
    expect(progress.lastAnsweredAt, answeredAt);
    expect((await store.watchExamResults(limit: 10).first).items, isEmpty);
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
      final store = DriftQuestionProgressStore(database, bankId: 'bank');
      addTearDown(store.close);

      final result =
          (await store.watchExamResults(limit: 10).first).items.single;
      expect(result.examId, 'simulacro');
      expect(result.finishedAt, finishedAt);
      expect(result.scoreRatio, 0.5);
      expect(
        result.settings,
        const ExamResultSettings(
          questionCount: 2,
          feedback: EndOfExamFeedback(),
        ),
      );
      expect(result.settings.isOfficialExam, isTrue);
      expect(await store.loadExamResultQuestions(1), hasLength(2));
    },
  );

  test('starts without presets when upgrading from version 2', () async {
    final schema = await verifier.schemaAt(2);
    final database = QuizDatabase(schema.newConnection());
    await verifier.migrateAndValidate(database, latestVersion);
    final store = DriftExamPresetStore(
      database,
      bankId: 'bank',
      defaultPresets: const [
        ExamPreset(id: 'quick', name: 'Rápido', questionCount: 10),
      ],
    );
    addTearDown(store.close);

    // The bank never read its presets, so it gets the default ones.
    expect((await store.loadPresets()).presets.map((preset) => preset.id), [
      'quick',
    ]);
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
    final progressStore = DriftQuestionProgressStore(
      database,
      bankId: 'bank',
      closeDatabase: () async {},
    );
    final presetStore = DriftExamPresetStore(
      database,
      bankId: 'bank',
      defaultPresets: const [],
    );
    addTearDown(presetStore.close);

    expect((await presetStore.loadPresets()).presets, const [
      ExamPreset(
        id: 'custom-1',
        name: 'Mío',
        questionCount: 20,
        feedback: ImmediateExamFeedback(),
      ),
    ]);
    final result =
        (await progressStore.watchExamResults(limit: 10).first).items.single;
    expect(
      result.settings,
      const ExamResultSettings(
        presetName: 'Mío',
        questionCount: 20,
        feedback: ImmediateExamFeedback(),
      ),
    );
    expect(result.settings.scoring, const PointsExamScoring());
    expect(result.settings.draw, const BalancedBySectionExamDraw());
    expect((result.points, result.maxPoints), (1.0, 2.0));
    final attempt = (await progressStore.loadExamAttempt())!;
    expect(attempt.settings.scoring, const PointsExamScoring());
    expect(attempt.settings.draw, const BalancedBySectionExamDraw());
  });
}
