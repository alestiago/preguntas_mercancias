import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_persistence/src/database/quiz_database.dart';
import 'package:quiz_questions/quiz_questions.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const quick = ExamPreset(
    id: 'quick',
    name: 'Repaso rápido',
    questionCount: 10,
    feedback: ImmediateExamFeedback(),
  );
  const long = ExamPreset(id: 'long', name: 'Largo', questionCount: 60);
  const custom = ExamPreset(
    id: 'custom-1',
    name: 'Mi simulacro',
    questionCount: 45,
  );

  late QuizDatabase database;
  late DriftExamPresetStore store;

  DriftExamPresetStore storeOf(String bankId) {
    return DriftExamPresetStore(
      database,
      bankId: bankId,
      defaultPresets: const [quick, long],
      // The database is closed by the main store.
      closeDatabase: () async {},
    );
  }

  setUp(() {
    database = QuizDatabase(NativeDatabase.memory());
    store = DriftExamPresetStore(
      database,
      bankId: 'bank',
      defaultPresets: const [quick, long],
    );
  });

  tearDown(() => store.close());

  Future<List<ExamPreset>> presets() async =>
      (await store.loadPresets()).presets;

  test('starts with the default presets, in order', () async {
    final list = await store.loadPresets();

    expect(list.presets, [quick, long]);
    expect(list.lastUsedId, isNull);
  });

  test('saves the scoring and draw of a preset', () async {
    final penalized = custom.copyWith(
      scoring: const PointsExamScoring(
        correctPoints: 1,
        incorrectPoints: -0.25,
        unansweredPoints: -0.1,
      ),
      draw: const UnansweredFirstExamDraw(),
    );

    await store.savePreset(penalized);

    expect(await presets(), [quick, long, penalized]);
    expect(
      (await storeOf('bank').loadPresets()).presets.last.draw,
      const UnansweredFirstExamDraw(),
    );
  });

  test('adds new presets last and edits them in place', () async {
    await store.savePreset(custom);
    await store.savePreset(quick.copyWith(questionCount: 15));

    expect(await presets(), [quick.copyWith(questionCount: 15), long, custom]);
  });

  test('keeps deleted defaults deleted on the next launch', () async {
    await store.deletePreset('quick');
    final relaunched = storeOf('bank');

    expect((await relaunched.loadPresets()).presets, [long]);
  });

  test('deleting a preset that does not exist does nothing', () async {
    await store.deletePreset('missing');

    expect(await presets(), [quick, long]);
  });

  test(
    'restoring defaults puts them back as shipped and keeps the user own',
    () async {
      await store.savePreset(custom);
      await store.deletePreset('quick');
      await store.savePreset(long.copyWith(name: 'Editado'));

      await store.restoreDefaultPresets();

      expect(await presets(), [long, custom, quick]);
    },
  );

  test('remembers the last exam or preset started', () async {
    await store.setLastUsedId('long');

    expect((await store.loadPresets()).lastUsedId, 'long');
  });

  test('keeps banks apart', () async {
    final otherStore = storeOf('other');
    await store.savePreset(custom);
    await store.setLastUsedId('custom-1');

    final other = await otherStore.loadPresets();
    expect(other.presets, [quick, long]);
    expect(other.lastUsedId, isNull);
  });

  test('watching emits the current presets, then every change', () async {
    final emissions = store.watchPresets().take(3).toList();
    await pumpEventQueue();
    await store.savePreset(custom);
    await pumpEventQueue();
    await store.setLastUsedId('custom-1');

    final lists = await emissions;
    expect(lists[0].presets, [quick, long]);
    expect(lists[1].presets, [quick, long, custom]);
    expect(lists[2].lastUsedId, 'custom-1');
  });
}
