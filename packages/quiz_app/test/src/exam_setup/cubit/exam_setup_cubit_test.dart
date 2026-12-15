import 'dart:math';

import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/exam_setup/cubit/exam_setup_cubit.dart';
import 'package:quiz_app/src/exam_setup/exam_option.dart';
import 'package:quiz_app/src/shared/feature_availability.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

const _quick = ExamPreset(id: 'quick', name: 'Rápido', questionCount: 10);
const _long = ExamPreset(id: 'long', name: 'Largo', questionCount: 60);

/// Three official exams free, unlimited with Premium.
const _threeOfficialExams = FeaturePolicy(
  free: {Feature.officialExam: UsageLimitFeatureRule(3)},
  grants: {
    Entitlement.premium: {Feature.officialExam: UnlimitedFeatureRule()},
  },
);

void main() {
  late FakeExamPresetRepository store;
  late FakeEntitlementRepository entitlements;

  setUp(() {
    store = FakeExamPresetRepository.closedAfterTest(
      defaultPresets: const [_quick, _long],
    );
    entitlements = FakeEntitlementRepository.closedAfterTest();
  });

  Future<ExamSetupCubit> watching({int? matchCount}) async {
    final cubit = ExamSetupCubit(
      examPresetRepository: store,
      entitlementRepository: entitlements,
      studyProgressRepository: FakeStudyProgressRepository.closedAfterTest(),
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

  group('when the app limits the official exam', () {
    setUp(() {
      entitlements = FakeEntitlementRepository.closedAfterTest(
        policy: _threeOfficialExams,
      );
    });

    OfficialExamOption officialOf(ExamSetupCubit cubit) =>
        readyOf(cubit).options.whereType<OfficialExamOption>().single;

    test('shows the free ones left', () async {
      final cubit = await watching();

      expect(
        officialOf(cubit).availability,
        const FeatureAvailable(remaining: 3, limit: 3),
      );
      expect(readyOf(cubit).selectedId, QuizAppFixtures.exam.id);
    });

    test('each start spends one, and presets spend none', () async {
      final cubit = await watching();
      final [official, quick, _] = readyOf(cubit).options;

      expect(await cubit.claimStart(quick), isTrue);
      expect(entitlements.usedFeatures, isEmpty);

      expect(await cubit.claimStart(official), isTrue);
      await pumpEventQueue();

      expect(entitlements.usedFeatures, [Feature.officialExam]);
      expect(
        officialOf(cubit).availability,
        const FeatureAvailable(remaining: 2, limit: 3),
      );
    });

    test('locks it once every free one is used, selects the next by default, '
        'and lets the user choose it', () async {
      final cubit = await watching();
      final official = officialOf(cubit);
      for (var i = 0; i < 3; i++) {
        expect(await cubit.claimStart(official), isTrue);
      }
      await pumpEventQueue();

      expect(await cubit.claimStart(official), isFalse);
      expect(
        officialOf(cubit).availability,
        const FeatureLocked(
          feature: Feature.officialExam,
          entitlement: Entitlement.premium,
          spentLimit: 3,
        ),
      );
      expect(officialOf(cubit).canStart, isFalse);
      expect(readyOf(cubit).selectedId, 'quick');

      // Still chosen when locked: the screen offers Premium to start it.
      cubit.select(QuizAppFixtures.exam.id);
      expect(readyOf(cubit).selectedId, QuizAppFixtures.exam.id);
    });

    test('unlocks it as soon as the user owns Premium', () async {
      entitlements = FakeEntitlementRepository.closedAfterTest(
        policy: _threeOfficialExams,
        uses: {Feature.officialExam: List.filled(3, DateTime(2026, 12, 1))},
      );
      final cubit = await watching();
      expect(officialOf(cubit).availability, isA<FeatureLocked>());

      await entitlements.setOverride({Entitlement.premium});
      await pumpEventQueue();

      expect(
        officialOf(cubit).availability,
        const FeatureAvailable(grantedBy: Entitlement.premium),
      );
    });

    test('hides it when the app turns it off for good', () async {
      entitlements = FakeEntitlementRepository.closedAfterTest(
        policy: const FeaturePolicy(
          free: {Feature.officialExam: LockedFeatureRule()},
        ),
      );
      final cubit = await watching();

      expect(readyOf(cubit).options.whereType<OfficialExamOption>(), isEmpty);
      expect(readyOf(cubit).selectedId, 'quick');
    });
  });

  group('drawQuestions', () {
    final questions = QuizAppFixtures.simulacroQuestions();
    final catalog = QuestionCatalog(questions);
    const mistakes = PresetOption(
      ExamPreset(
        id: 'mistakes',
        name: 'Fallos',
        questionCount: 1,
        draw: MistakesFirstExamDraw(),
      ),
      isAvailable: true,
    );

    ExamSetupCubit drawing(StudyProgressRepository progressStore) {
      final cubit = ExamSetupCubit(
        examPresetRepository: store,
        entitlementRepository: entitlements,
        studyProgressRepository: progressStore,
        officialExam: QuizAppFixtures.exam,
      );
      addTearDown(cubit.close);
      return cubit;
    }

    test('favors the mistakes the progress holds', () async {
      final progressStore = FakeStudyProgressRepository.closedAfterTest();
      final failed = questions[9];
      await progressStore.recordAnswer(
        QuizAppFixtures.answerRecord(failed, correct: false),
      );

      final drawn = await drawing(progressStore)
          .drawQuestions(mistakes, catalog, random: Random(0));

      expect(drawn, [failed]);
    });

    test('draws from every question when the progress fails', () async {
      final drawn = await drawing(_failingStore())
          .drawQuestions(mistakes, catalog, random: Random(0));

      expect(drawn, hasLength(1));
    });

    test('a draw of every question does not read the progress', () async {
      final drawn = await drawing(_failingStore()).drawQuestions(
        const OfficialExamOption(QuizAppFixtures.exam, isAvailable: true),
        catalog,
        random: Random(0),
      );

      expect(drawn, hasLength(QuizAppFixtures.exam.questionCount));
    });
  });
}

/// A progress store that fails to load, as a broken database would. Closed
/// after the test.
_FailingSnapshotStore _failingStore() {
  final store = _FailingSnapshotStore();
  addTearDown(store.close);
  return store;
}

final class _FailingSnapshotStore extends FakeStudyProgressRepository {
  @override
  Future<QuestionProgressSnapshot> loadSnapshot() =>
      Future.error(StateError('No database.'));
}
