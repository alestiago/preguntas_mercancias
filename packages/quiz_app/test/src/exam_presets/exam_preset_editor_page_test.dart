import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';

const _penalty = ExamPreset(
  id: 'penalty',
  name: 'Con penalización',
  questionCount: 40,
  feedback: ImmediateExamFeedback(),
  scoring: PointsExamScoring(incorrectPoints: -0.25),
  draw: MistakesFirstExamDraw(),
);

void main() {
  late FakeExamPresetRepository presetStore;

  setUp(() {
    presetStore = FakeExamPresetRepository.closedAfterTest(
      defaultPresets: const [_penalty],
    );
  });

  Future<QuizAppRobot> openPresets(
    WidgetTester tester, {
    FakeStudyProgressRepository? studyProgress,
    Glossary glossary = Glossary.empty,
  }) async {
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      examRepository: FakeExamRepository.closedAfterTest(),
      studyProgressRepository: studyProgress,
      examPresetRepository: presetStore,
      loadGlossary: () async => glossary,
    );
    final robot = QuizAppRobot(tester);
    await robot.openSettings();
    await robot.openExamPresets();
    return robot;
  }

  Finder resetButton() => find.byKey(ExamPresetEditorPage.resetButtonKey);

  bool isEnabled(WidgetTester tester, Finder button) =>
      tester.widget<TextButton>(button).onPressed != null;

  testWidgets('shows the rules of a preset', (tester) async {
    final robot = await openPresets(tester);

    await robot.openExamPreset('penalty');
    await robot.scroll(400);

    expect(find.text('Qué preguntas salen'), findsOneWidget);
    expect(
      find.textContaining('Primero las que fallaste y aún no has vuelto'),
      findsOneWidget,
    );
    expect(find.text('Puntuación'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(
          ExamPresetEditorPage.pointsKey(ExamScoringField.incorrect),
        ),
        matching: find.text('−0,25'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('counts the questions each draw favors', (tester) async {
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final [first, _] = QuizAppFixtures.questions();
    await studyProgress.recordAnswer(
      QuizAppFixtures.answerRecord(first, correct: false),
    );
    final robot = await openPresets(tester, studyProgress: studyProgress);

    await robot.openExamPreset('penalty');
    await robot.scroll(300);

    Finder inControl(String text) => find.descendant(
      of: find.byKey(ExamPresetEditorPage.drawControlKey),
      matching: find.text(text),
    );
    expect(inControl('2 preguntas'), findsOneWidget);
    expect(inControl('1 pregunta'), findsNWidgets(2));
  });

  testWidgets('saves which questions come out and their points', (
    tester,
  ) async {
    final robot = await openPresets(tester);

    await robot.createExamPreset();
    await robot.choosePresetDraw('Sin responder');
    await robot.changePresetPoints(ExamScoringField.correct, 2);
    await robot.changePresetPoints(ExamScoringField.incorrect, -2);
    await robot.changePresetPoints(ExamScoringField.unanswered, -1);
    await robot.savePreset(name: 'Exigente');

    final created = presetStore.presets.last;
    expect(created.draw, const UnansweredFirstExamDraw());
    expect(
      created.scoring,
      const PointsExamScoring(
        correctPoints: 1.5,
        incorrectPoints: -0.5,
        unansweredPoints: -0.25,
      ),
    );
    expect(
      find.textContaining(
        'primero sin responder · acierto +1,5 · fallo −0,5 · en blanco −0,25',
      ),
      findsOneWidget,
    );
  });

  testWidgets('hides the definitions of terms when asked, if the bank has '
      'them', (tester) async {
    final robot = await openPresets(
      tester,
      glossary: QuizAppFixtures.glossary(),
    );

    await robot.createExamPreset();
    expect(
      find.byKey(ExamPresetEditorPage.termDefinitionsSwitchKey),
      findsOneWidget,
    );
    await robot.savePreset(name: 'Sin ayudas', termDefinitions: false);

    final created = presetStore.presets.last;
    expect(created.termDefinitions, const HiddenExamTermDefinitions());
  });

  testWidgets('keeps the definitions of terms by default', (tester) async {
    final robot = await openPresets(
      tester,
      glossary: QuizAppFixtures.glossary(),
    );

    await robot.createExamPreset();
    await robot.savePreset(name: 'Con ayudas');

    final created = presetStore.presets.last;
    expect(created.termDefinitions, const AvailableExamTermDefinitions());
  });

  testWidgets('has no switch for definitions in a bank without terms', (
    tester,
  ) async {
    final robot = await openPresets(tester);

    await robot.createExamPreset();

    expect(
      find.byKey(ExamPresetEditorPage.termDefinitionsSwitchKey),
      findsNothing,
    );
  });

  testWidgets('the points sheet stops at the limits of each answer', (
    tester,
  ) async {
    final robot = await openPresets(tester);

    await robot.createExamPreset();
    await robot.changePresetPoints(ExamScoringField.incorrect, 3);

    expect(
      find.descendant(
        of: find.byKey(
          ExamPresetEditorPage.pointsKey(ExamScoringField.incorrect),
        ),
        matching: find.text('0'),
      ),
      findsOneWidget,
      reason: 'An incorrect answer cannot add points.',
    );
  });

  testWidgets('brings back the official rules and keeps the name', (
    tester,
  ) async {
    final robot = await openPresets(tester);

    await robot.openExamPreset('penalty');
    await robot.scroll(400);
    expect(isEnabled(tester, resetButton()), isTrue);
    await tester.tap(resetButton());
    await tester.pumpAndSettle();

    expect(isEnabled(tester, resetButton()), isFalse);
    await robot.savePreset();

    expect(
      presetStore.presets.last,
      const ExamPreset(
        id: 'penalty',
        name: 'Con penalización',
        questionCount: 30,
      ),
    );
  });

  testWidgets('a new preset starts with the official rules', (tester) async {
    final robot = await openPresets(tester);

    await robot.createExamPreset();
    await robot.scroll(400);

    expect(isEnabled(tester, resetButton()), isFalse);
  });

  testWidgets('keeps the save button pinned below the scrolling rules', (
    tester,
  ) async {
    final robot = await openPresets(tester);
    await robot.createExamPreset();
    final saveButton = find.byKey(ExamPresetEditorPage.saveButtonKey);
    final before = tester.getRect(saveButton);

    await robot.scroll(400);

    expect(tester.getRect(saveButton), before);
    expect(
      find.ancestor(of: saveButton, matching: find.byType(Scrollable)),
      findsNothing,
    );
  });

  testWidgets('stretches the save button across the content', (tester) async {
    tester.useViewport(TestViewport.phone);
    final robot = await openPresets(tester);
    await robot.createExamPreset();

    expect(
      tester.getSize(find.byKey(ExamPresetEditorPage.saveButtonKey)).width,
      TestViewport.phone.size.width - 2 * AppLayout.pageHorizontalInset,
    );
  });

  testWidgets('limits the save button to the content width on wide screens', (
    tester,
  ) async {
    tester.useViewport(TestViewport.tablet);
    final robot = await openPresets(tester);
    await robot.createExamPreset();

    expect(
      tester.getSize(find.byKey(ExamPresetEditorPage.saveButtonKey)).width,
      AppLayout.maxContentWidth - 2 * AppLayout.pageHorizontalInset,
    );
  });
}
