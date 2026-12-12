import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:exam_preset_repository/exam_preset_repository.dart';
import 'package:quiz_database/quiz_database.dart';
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
  late DriftExamPresetRepository repository;

  DriftExamPresetRepository repositoryOf(String bankId) {
    return DriftExamPresetRepository(
      database,
      bankId: bankId,
      defaultPresets: const [quick, long],
    );
  }

  setUp(() {
    database = QuizDatabase(NativeDatabase.memory());
    repository = repositoryOf('bank');
  });

  // The repository doesn't own the database: the test opened it.
  tearDown(() async {
    await repository.close();
    await database.close();
  });

  Future<List<ExamPreset>> presets() async =>
      (await repository.loadPresets()).presets;

  test('starts with the default presets, in order', () async {
    final list = await repository.loadPresets();

    expect(list.presets, [quick, long]);
    expect(list.lastUsedId, isNull);
  });

  test('saves the scoring, draw and term definitions of a preset', () async {
    final penalized = custom.copyWith(
      scoring: const PointsExamScoring(
        correctPoints: 1,
        incorrectPoints: -0.25,
        unansweredPoints: -0.1,
      ),
      draw: const UnansweredFirstExamDraw(),
      termDefinitions: const HiddenExamTermDefinitions(),
    );

    await repository.savePreset(penalized);

    expect(await presets(), [quick, long, penalized]);
    final reloaded = (await repositoryOf('bank').loadPresets()).presets.last;
    expect(reloaded.draw, const UnansweredFirstExamDraw());
    expect(reloaded.termDefinitions, const HiddenExamTermDefinitions());
  });

  test('adds new presets last and edits them in place', () async {
    await repository.savePreset(custom);
    await repository.savePreset(quick.copyWith(questionCount: 15));

    expect(await presets(), [quick.copyWith(questionCount: 15), long, custom]);
  });

  test('keeps deleted defaults deleted on the next launch', () async {
    await repository.deletePreset('quick');
    final relaunched = repositoryOf('bank');

    expect((await relaunched.loadPresets()).presets, [long]);
  });

  test('deleting a preset that does not exist does nothing', () async {
    await repository.deletePreset('missing');

    expect(await presets(), [quick, long]);
  });

  test(
    'restoring defaults puts them back as shipped and keeps the user own',
    () async {
      await repository.savePreset(custom);
      await repository.deletePreset('quick');
      await repository.savePreset(long.copyWith(name: 'Editado'));

      await repository.restoreDefaultPresets();

      expect(await presets(), [long, custom, quick]);
    },
  );

  test('remembers the last exam or preset started', () async {
    await repository.setLastUsedId('long');

    expect((await repository.loadPresets()).lastUsedId, 'long');
  });

  test('keeps banks apart', () async {
    final otherRepository = repositoryOf('other');
    await repository.savePreset(custom);
    await repository.setLastUsedId('custom-1');

    final other = await otherRepository.loadPresets();
    expect(other.presets, [quick, long]);
    expect(other.lastUsedId, isNull);
  });

  test('watching emits the current presets, then every change', () async {
    final emissions = repository.watchPresets().take(3).toList();
    await pumpEventQueue();
    await repository.savePreset(custom);
    await pumpEventQueue();
    await repository.setLastUsedId('custom-1');

    final lists = await emissions;
    expect(lists[0].presets, [quick, long]);
    expect(lists[1].presets, [quick, long, custom]);
    expect(lists[2].lastUsedId, 'custom-1');
  });
}
