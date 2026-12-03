import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_persistence/src/database/quiz_database.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;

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
    await verifier.migrateAndValidate(database, 2);
    final store = DriftQuestionProgressStore(database, bankId: 'bank');
    addTearDown(store.close);

    final history = await store.loadAnswerHistory(limit: 10);
    expect(history.answers, [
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
    expect((await store.loadExamResults(limit: 10)).results, isEmpty);
  });
}
