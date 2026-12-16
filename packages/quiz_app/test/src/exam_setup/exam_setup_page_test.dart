import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app/src/premium/widgets/premium_badge.dart';
import 'package:quiz_app/src/premium/widgets/premium_icon.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';

const _quick = ExamPreset(
  id: 'quick',
  name: 'Repaso rápido',
  questionCount: 2,
  feedback: ImmediateExamFeedback(),
);
const _long = ExamPreset(id: 'long', name: 'Largo', questionCount: 60);

void main() {
  late FakeExamRepository progressStore;
  late FakeStudyProgressRepository studyProgress;
  late FakeExamPresetRepository presetStore;
  late FakeEntitlementRepository entitlements;

  setUp(() {
    progressStore = FakeExamRepository.closedAfterTest();
    studyProgress = FakeStudyProgressRepository.closedAfterTest();
    presetStore = FakeExamPresetRepository.closedAfterTest(
      defaultPresets: const [_quick, _long],
    );
    entitlements = FakeEntitlementRepository.closedAfterTest();
  });

  Future<QuizAppRobot> pumpApp(WidgetTester tester) async {
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
      examPresetRepository: presetStore,
      entitlementRepository: entitlements,
    );
    return QuizAppRobot(tester);
  }

  Finder option(String id) => find.byKey(ExamSetupPage.optionKey(id));

  bool isSelected(WidgetTester tester, String id) =>
      tester.widget<AppChoiceTile>(option(id)).state == AppChoiceState.selected;

  bool isEnabled(WidgetTester tester, String id) =>
      tester.widget<AppChoiceTile>(option(id)).onTap != null;

  /// Answers both questions of the quick preset and finishes it.
  Future<void> finishQuickPreset(QuizAppRobot robot) async {
    await robot.answer(QuestionOption.a);
    await robot.continueSession();
    await robot.answer(QuestionOption.a);
    await robot.continueSession();
  }

  testWidgets('offers the official exam first, locked and selected', (
    tester,
  ) async {
    final robot = await pumpApp(tester);

    await robot.openSimulacroSetup();

    expect(find.text('Nuevo simulacro'), findsOneWidget);
    expect(find.text('Examen oficial'), findsOneWidget);
    expect(find.text('30 preguntas · corrección al final'), findsOneWidget);
    expect(
      find.descendant(
        of: option('simulacro'),
        matching: find.byIcon(Icons.lock_outline),
      ),
      findsOneWidget,
    );
    expect(find.text('Repaso rápido'), findsOneWidget);
    expect(find.text('2 preguntas · corrección al momento'), findsOneWidget);
    expect(
      tester.getTopLeft(option('simulacro')).dy,
      lessThan(tester.getTopLeft(option('quick')).dy),
    );
    expect(isSelected(tester, 'simulacro'), isTrue);

    await robot.startSimulacro();

    expect(find.text('Pregunta 1 de 30'), findsOneWidget);
    expect(presetStore.lastUsedId, 'simulacro');
  });

  group('when the app gives three official exams for free', () {
    FakeEntitlementRepository limited({
      required int used,
    }) => FakeEntitlementRepository.closedAfterTest(
      policy: const FeaturePolicy(
        free: {Feature.officialExam: UsageLimitFeatureRule(3)},
        grants: {
          Entitlement.premium: {Feature.officialExam: UnlimitedFeatureRule()},
        },
      ),
      uses: {Feature.officialExam: List.filled(used, DateTime(2026, 12, 1))},
    );

    Finder freeUses() => find.byKey(ExamSetupPage.freeUsesKey);

    Finder inFreeUses(Finder matching) =>
        find.descendant(of: freeUses(), matching: matching);

    Finder startButton() => find.byKey(ExamSetupPage.startButtonKey);

    testWidgets('says how many are left above the start button, and starting '
        'one spends it', (tester) async {
      entitlements = limited(used: 2);
      final robot = await pumpApp(tester);

      await robot.openSimulacroSetup();

      expect(isSelected(tester, 'simulacro'), isTrue);
      // Marked with the Premium badge, without words.
      expect(
        find.descendant(
          of: option('simulacro'),
          matching: find.byTooltip('Premium'),
        ),
        findsOne,
      );
      expect(
        find.descendant(
          of: option('simulacro'),
          matching: find.text('Premium'),
        ),
        findsNothing,
      );
      expect(
        inFreeUses(
          find.text(
            'Te queda 1 de 3 simulacros gratis de Examen oficial',
            findRichText: true,
          ),
        ),
        findsOne,
      );
      // A tick for each one done.
      expect(inFreeUses(find.byIcon(Icons.check)), findsNWidgets(2));
      // Limited, the start button is Premium's, and starts at once.
      expect(
        find.descendant(of: startButton(), matching: find.byType(PremiumIcon)),
        findsOne,
      );
      expect(tester.getSemantics(startButton()).label, contains('Premium'));

      await robot.startSimulacro();

      expect(find.text('Pregunta 1 de 30'), findsOneWidget);
      expect(entitlements.uses[Feature.officialExam], hasLength(3));
    });

    testWidgets('once all are used, a preset is chosen and starts', (
      tester,
    ) async {
      entitlements = limited(used: 3);
      final robot = await pumpApp(tester);

      await robot.openSimulacroSetup();

      expect(isSelected(tester, 'quick'), isTrue);
      // A preset the app doesn't limit has no line.
      expect(freeUses(), findsNothing);

      await robot.startSimulacro();

      expect(find.text('Pregunta 1 de 2'), findsOneWidget);
      expect(entitlements.usedFeatures, isEmpty);
    });

    testWidgets('choosing it once all are used asks for Premium to start', (
      tester,
    ) async {
      entitlements = limited(used: 3);
      final robot = await pumpApp(tester);
      await robot.openSimulacroSetup();

      await tester.tap(option('simulacro'));
      await tester.pumpAndSettle();

      expect(isSelected(tester, 'simulacro'), isTrue);
      expect(
        inFreeUses(
          find.text(
            'Has hecho tus 3 simulacros gratis de Examen oficial',
            findRichText: true,
          ),
        ),
        findsOne,
      );
      expect(inFreeUses(find.byIcon(Icons.check)), findsNWidgets(3));
      expect(
        find.descendant(of: startButton(), matching: find.byType(PremiumIcon)),
        findsOne,
      );

      // Without the word on screen, screen readers still say it.
      final semantics = tester.ensureSemantics();
      expect(tester.getSemantics(startButton()).label, contains('Premium'));
      expect(tester.getSemantics(startButton()).label, contains('Empezar'));
      semantics.dispose();

      await tester.tap(startButton());
      await tester.pumpAndSettle();

      expect(find.text('Aprende sin límites'), findsOne);

      await tester.tapOutsideModal();

      expect(find.byType(PremiumSheetView), findsNothing);
      expect(isSelected(tester, 'simulacro'), isTrue);
      expect(entitlements.usedFeatures, isEmpty);
    });

    testWidgets('buying Premium unlocks it, still marked, ready to start', (
      tester,
    ) async {
      entitlements = limited(used: 3);
      final robot = await pumpApp(tester);
      await robot.openSimulacroSetup();
      await tester.tap(option('simulacro'));
      await tester.pumpAndSettle();
      await tester.tap(startButton());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(PremiumSheetView.buyButtonKey));
      await tester.pumpAndSettle();

      expect(find.byType(PremiumSheetView), findsNothing);
      expect(isSelected(tester, 'simulacro'), isTrue);
      expect(freeUses(), findsNothing);
      // Bought, it keeps Premium's mark, and starts without the sheet.
      expect(
        find.descendant(of: startButton(), matching: find.byType(PremiumIcon)),
        findsOne,
      );

      await robot.startSimulacro();

      expect(find.byType(PremiumSheetView), findsNothing);
      expect(find.text('Pregunta 1 de 30'), findsOneWidget);
    });

    testWidgets('a user with Premium sees its mark and starts at once', (
      tester,
    ) async {
      entitlements = limited(used: 3);
      await entitlements.setOverride({Entitlement.premium});
      final robot = await pumpApp(tester);
      await robot.openSimulacroSetup();

      expect(
        find.descendant(
          of: option('simulacro'),
          matching: find.byType(PremiumBadge),
        ),
        findsOne,
      );
      expect(freeUses(), findsNothing);

      await tester.tap(option('simulacro'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: startButton(), matching: find.byType(PremiumIcon)),
        findsOne,
      );

      await robot.startSimulacro();

      expect(find.byType(PremiumSheetView), findsNothing);
      expect(find.text('Pregunta 1 de 30'), findsOneWidget);
    });
  });

  testWidgets('starts a preset and saves a copy of its settings', (
    tester,
  ) async {
    final robot = await pumpApp(tester);

    await robot.openSimulacroSetup();
    await robot.chooseSimulacroOption('quick');
    await robot.startSimulacro();

    expect(find.text('Pregunta 1 de 2'), findsOneWidget);
    await finishQuickPreset(robot);

    expect(find.text('Resultado del simulacro'), findsOneWidget);
    final (result, _) = progressStore.recordedExamResults.single;
    expect(result.examId, 'quick');
    expect(
      result.settings,
      const ExamResultSettings(
        presetName: 'Repaso rápido',
        questionCount: 2,
        feedback: ImmediateExamFeedback(),
      ),
    );
    expect(presetStore.lastUsedId, 'quick');
  });

  testWidgets('a preset of mistakes draws the questions still failed', (
    tester,
  ) async {
    presetStore = FakeExamPresetRepository.closedAfterTest(
      defaultPresets: const [
        ExamPreset(
          id: 'mistakes',
          name: 'Mis fallos',
          questionCount: 1,
          draw: MistakesFirstExamDraw(),
        ),
      ],
    );
    final questions = QuizAppFixtures.simulacroQuestions();
    final failed = questions[9];
    final fixed = questions[20];
    Future<void> answer(Question question, QuestionOption option) {
      return studyProgress.recordAnswer(
        QuizAppFixtures.answerRecord(
          question,
          selectedOption: option,
          answeredAt: DateTime(2026, 12, 9),
        ),
      );
    }

    await answer(failed, QuestionOption.b);
    await answer(fixed, QuestionOption.b);
    await answer(fixed, QuestionOption.a);
    final robot = await pumpApp(tester);

    await robot.openSimulacroSetup();
    await robot.chooseSimulacroOption('mistakes');
    await robot.startSimulacro();

    expect(find.text('Pregunta 1 de 1'), findsOneWidget);
    expect(find.text(failed.code), findsOneWidget);
  });

  testWidgets('a preset of unanswered questions draws one never answered', (
    tester,
  ) async {
    presetStore = FakeExamPresetRepository.closedAfterTest(
      defaultPresets: const [
        ExamPreset(
          id: 'unanswered',
          name: 'Sin responder',
          questionCount: 1,
          draw: UnansweredFirstExamDraw(),
        ),
      ],
    );
    final [...answered, neverAnswered] = QuizAppFixtures.simulacroQuestions();
    for (final question in answered) {
      await studyProgress.recordAnswer(
        QuizAppFixtures.answerRecord(
          question,
          selectedOption: question.correctOption,
          answeredAt: DateTime(2026, 12, 9),
        ),
      );
    }
    final robot = await pumpApp(tester);

    await robot.openSimulacroSetup();
    await robot.chooseSimulacroOption('unanswered');
    await robot.startSimulacro();

    expect(find.text('Pregunta 1 de 1'), findsOneWidget);
    expect(find.text(neverAnswered.code), findsOneWidget);
  });

  group('a preset that penalizes', () {
    Future<QuizAppRobot> start(
      WidgetTester tester, {
      required ExamFeedback feedback,
    }) async {
      presetStore = FakeExamPresetRepository.closedAfterTest(
        defaultPresets: [
          ExamPreset(
            id: 'penalty',
            name: 'Con penalización',
            questionCount: 2,
            feedback: feedback,
            scoring: const PointsExamScoring(incorrectPoints: -0.25),
          ),
        ],
      );
      final robot = await pumpApp(tester);
      await robot.openSimulacroSetup();
      await robot.chooseSimulacroOption('penalty');
      await robot.startSimulacro();
      return robot;
    }

    testWidgets('reminds what a mistake takes away when results wait', (
      tester,
    ) async {
      await start(tester, feedback: const EndOfExamFeedback());

      expect(
        find.text('Cada fallo resta 0,25. En blanco no resta.'),
        findsOneWidget,
      );
      expect(find.byKey(PracticePageAppBar.scorePillKey), findsNothing);
    });

    testWidgets('scores each answer in points when results show', (
      tester,
    ) async {
      final robot = await start(
        tester,
        feedback: const ImmediateExamFeedback(),
      );

      await robot.answer(QuestionOption.b);

      expect(find.text('−0,25 puntos'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(AnswerVerdictBanner.pointsKey)).data,
        '−0,25',
      );

      await robot.continueSession();
      await robot.answer(QuestionOption.a);

      expect(find.text('0,75 puntos'), findsOneWidget);
    });

    testWidgets('finishes with the points and the settings it followed', (
      tester,
    ) async {
      final robot = await start(
        tester,
        feedback: const ImmediateExamFeedback(),
      );

      await robot.answer(QuestionOption.b);
      await robot.continueSession();
      await robot.answer(QuestionOption.a);
      await robot.continueSession();

      expect(find.text('0,75 de 2 puntos', findRichText: true), findsOneWidget);
      await robot.openExamResultSettings();
      expect(find.text('Con penalización'), findsOneWidget);
    });
  });

  testWidgets('selects the preset started last', (tester) async {
    presetStore.lastUsedId = 'long';
    final robot = await pumpApp(tester);

    await robot.openSimulacroSetup();

    expect(isSelected(tester, 'long'), isTrue);
    expect(isSelected(tester, 'simulacro'), isFalse);
  });

  testWidgets('creates a preset and comes back with it selected', (
    tester,
  ) async {
    final robot = await pumpApp(tester);

    await robot.openSimulacroSetup();
    await robot.createPresetFromSimulacroSetup();
    expect(find.text('Nueva plantilla'), findsWidgets);
    await robot.savePreset(name: 'Mini', questionCount: 3);

    expect(find.text('Nuevo simulacro'), findsOneWidget);
    final created = presetStore.presets.last;
    expect(created.name, 'Mini');
    expect(created.id, startsWith(ExamPreset.customIdPrefix));
    expect(isSelected(tester, created.id), isTrue);

    await robot.startSimulacro();

    expect(find.text('Pregunta 1 de 3'), findsOneWidget);
  });

  group('from a search', () {
    Future<QuizAppRobot> openFromSearch(WidgetTester tester) async {
      final robot = await pumpApp(tester);
      await robot.openSearch();
      // The eight questions of section 1A.
      await robot.searchFor('1A');
      await robot.startSimulacroFromSearch();
      return robot;
    }

    testWidgets('disables what needs more questions than matched', (
      tester,
    ) async {
      await openFromSearch(tester);

      expect(find.text('8 preguntas coinciden con «1A».'), findsOneWidget);
      expect(isEnabled(tester, 'simulacro'), isFalse);
      expect(isEnabled(tester, 'long'), isFalse);
      expect(isEnabled(tester, 'quick'), isTrue);
      expect(
        find.descendant(
          of: option('simulacro'),
          matching: find.textContaining('No hay suficientes preguntas'),
        ),
        findsOneWidget,
      );
      expect(find.text('Todas las coincidencias'), findsOneWidget);
      expect(isSelected(tester, 'all-matches'), isTrue);
    });

    testWidgets('draws every match, all from the search', (tester) async {
      final robot = await openFromSearch(tester);

      await robot.startSimulacro();

      expect(find.text('Pregunta 1 de 8'), findsOneWidget);
      expect(find.textContaining('1A pregunta'), findsOneWidget);
      // All matches is never remembered as the last one used.
      expect(presetStore.lastUsedId, isNull);
    });

    testWidgets('saves the search and goes back to it', (tester) async {
      final robot = await openFromSearch(tester);

      await robot.chooseSimulacroOption('quick');
      await robot.startSimulacro();
      await finishQuickPreset(robot);

      final (result, questions) = progressStore.recordedExamResults.single;
      expect(result.settings.searchText, '1A');
      expect(result.settings.presetName, 'Repaso rápido');
      expect(result.settings.isOfficialExam, isFalse);
      expect(questions.every((question) => question.section == '1A'), isTrue);
      expect(find.text('Volver a la búsqueda'), findsOneWidget);

      await robot.leaveSummary();

      expect(find.widgetWithText(TextField, '1A'), findsOneWidget);
      expect(find.byKey(QuestionSearchView.simulacroButtonKey), findsOneWidget);
    });
  });
}
