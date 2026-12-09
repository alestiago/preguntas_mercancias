import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/exam_setup/cubit/exam_setup_cubit.dart';
import 'package:quiz_app/src/exam_setup/exam_option.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

const _quick = ExamPreset(id: 'quick', name: 'Rápido', questionCount: 10);
const _long = ExamPreset(id: 'long', name: 'Largo', questionCount: 60);

void main() {
  late FakeExamPresetStore store;

  setUp(() {
    store = FakeExamPresetStore.closedAfterTest(
      defaultPresets: const [_quick, _long],
    );
  });

  Future<ExamSetupCubit> watching({int? matchCount}) async {
    final cubit = ExamSetupCubit(
      examPresetStore: store,
      officialExam: QuizAppFixtures.exam,
      matchCount: matchCount,
    )..watch();
    addTearDown(cubit.close);
    await pumpEventQueue();
    return cubit;
  }

  ExamChoices readyOf(ExamSetupCubit cubit) => cubit.state.valueOrNull!;

  test('lists the official exam, then the presets', () async {
    final cubit = await watching();

    expect(readyOf(cubit).options, const [
      OfficialExamOption(QuizAppFixtures.exam, isAvailable: true),
      PresetOption(_quick, isAvailable: true),
      PresetOption(_long, isAvailable: true),
    ]);
    expect(readyOf(cubit).selectedId, QuizAppFixtures.exam.id);
  });

  test('selects the one started last, if it still exists', () async {
    store.lastUsedId = 'long';
    expect(readyOf(await watching()).selectedId, 'long');

    store.lastUsedId = 'deleted';
    expect(readyOf(await watching()).selectedId, QuizAppFixtures.exam.id);
  });

  test('keeps a choice of a preset that is listed later', () async {
    final cubit = await watching();
    const created = ExamPreset(id: 'custom-1', name: 'Nueva', questionCount: 5);

    cubit.select(created.id);
    expect(readyOf(cubit).selectedId, QuizAppFixtures.exam.id);
    await store.savePreset(created);
    await pumpEventQueue();

    expect(readyOf(cubit).selectedId, created.id);
  });

  test('from a search, disables what needs more questions', () async {
    final cubit = await watching(matchCount: 20);
    final options = readyOf(cubit).options;

    expect(options.map((option) => option.isAvailable), [
      false, // 30 questions
      true,
      false,
      true, // All matches
    ]);
    expect(options.last, isA<AllMatchesOption>());
    expect(options.last.exam.questionCount, 20);
    expect(readyOf(cubit).selectedId, AllMatchesOption.optionId);

    cubit.select(QuizAppFixtures.exam.id);
    expect(readyOf(cubit).selectedId, AllMatchesOption.optionId);
    cubit.select('quick');
    expect(readyOf(cubit).selectedId, 'quick');
  });

  test('remembers what was started, but not all matches', () async {
    final cubit = await watching(matchCount: 20);
    final [_, quick, _, allMatches] = readyOf(cubit).options;

    await cubit.recordStarted(allMatches);
    expect(store.lastUsedId, isNull);
    await cubit.recordStarted(quick);
    expect(store.lastUsedId, 'quick');
  });

  test('a failure to remember what was started is not fatal', () async {
    final cubit = await watching();
    store.writeError = StateError('Write failed.');

    await cubit.recordStarted(readyOf(cubit).options.first);

    expect(cubit.state, isA<AsyncData<ExamChoices>>());
  });

  test('fails when the presets do not load, and retries', () async {
    store.loadError = StateError('Load failed.');
    final cubit = await watching();
    expect(cubit.state, isA<AsyncFailure<ExamChoices>>());

    store.loadError = null;
    cubit.watch();
    await pumpEventQueue();
    expect(cubit.state, isA<AsyncData<ExamChoices>>());
  });
}
