import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app/src/premium/widgets/premium_icon.dart';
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
    FakeEntitlementRepository? entitlements,
    Glossary glossary = Glossary.empty,
  }) async {
    await tester.pumpApp(
      entitlementRepository: entitlements,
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

  Finder inRow(Key row, String text) =>
      find.descendant(of: find.byKey(row), matching: find.text(text));

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  testWidgets('shows each rule of a preset in its row', (tester) async {
    final robot = await openPresets(tester);

    await robot.openExamPreset('penalty');

    expect(
      inRow(ExamPresetEditorPage.questionCountRowKey, '40 preguntas'),
      findsOne,
    );
    expect(
      inRow(ExamPresetEditorPage.drawRowKey, 'Las que fallaste'),
      findsOne,
    );
    expect(
      inRow(ExamPresetEditorPage.feedbackRowKey, 'En cada pregunta'),
      findsOne,
    );
    for (final part in ['+1 (Acierto),', '−0,25 (Fallo),', '+0 (En blanco)']) {
      expect(inRow(ExamPresetEditorPage.scoringRowKey, part), findsOne);
    }
  });

  testWidgets('tags the rules that differ from the official exam', (
    tester,
  ) async {
    final robot = await openPresets(tester);

    await robot.openExamPreset('penalty');

    expect(find.text('Cambiado'), findsNWidgets(4));
  });

  testWidgets('counts the questions each draw favors', (tester) async {
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final [first, _] = QuizAppFixtures.questions();
    await studyProgress.recordAnswer(
      QuizAppFixtures.answerRecord(first, correct: false),
    );
    final robot = await openPresets(tester, studyProgress: studyProgress);

    await robot.openExamPreset('penalty');
    await tapKey(tester, ExamPresetEditorPage.drawRowKey);

    Finder inOption(ExamDraw draw, String text) => find.descendant(
      of: find.byKey(ExamPresetEditorPage.drawOptionKey(draw)),
      matching: find.text(text),
    );
    expect(
      inOption(const BalancedBySectionExamDraw(), '2 preguntas'),
      findsOne,
    );
    expect(inOption(const UnansweredFirstExamDraw(), '1 pregunta'), findsOne);
    expect(inOption(const MistakesFirstExamDraw(), '1 pregunta'), findsOne);
  });

  group('the sheet with the number of questions', () {
    Finder field() => find.byKey(ExamPresetEditorPage.questionCountFieldKey);

    String typed(WidgetTester tester) => tester
        .widget<EditableText>(
          find.descendant(of: field(), matching: find.byType(EditableText)),
        )
        .controller
        .text;

    testWidgets('moves it by five, or to a shortcut', (tester) async {
      final robot = await openPresets(tester);
      await robot.createExamPreset();
      await tapKey(tester, ExamPresetEditorPage.questionCountRowKey);

      await tester.tap(find.byTooltip('Más preguntas'));
      await tester.pumpAndSettle();
      expect(typed(tester), '35');

      await tester.tap(find.text('100'));
      await tester.pumpAndSettle();
      expect(typed(tester), '100');
      await tapKey(tester, ExamPresetEditorPage.sheetDoneButtonKey);

      expect(
        inRow(ExamPresetEditorPage.questionCountRowKey, '100 preguntas'),
        findsOne,
      );
      expect(find.text('Cambiado'), findsOne);
    });

    testWidgets('keeps the last number in range', (tester) async {
      final robot = await openPresets(tester);
      await robot.createExamPreset();
      await tapKey(tester, ExamPresetEditorPage.questionCountRowKey);

      await tester.enterText(field(), '0');
      await tester.pumpAndSettle();
      expect(find.text('Escribe un número del 1 al 999.'), findsOne);
      await tapKey(tester, ExamPresetEditorPage.sheetDoneButtonKey);
      expect(field(), findsOne, reason: '«Listo» waits for a valid number.');

      // Closes it by tapping above it.
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(field(), findsNothing);
      expect(
        inRow(ExamPresetEditorPage.questionCountRowKey, '30 preguntas'),
        findsOne,
      );
    });
  });

  testWidgets('chooses when answers are corrected', (tester) async {
    final robot = await openPresets(tester);
    await robot.createExamPreset();

    await robot.savePreset(name: 'Estudio', immediateFeedback: true);

    expect(presetStore.presets.last.feedback, const ImmediateExamFeedback());
  });

  testWidgets('saves which questions come out and their points', (
    tester,
  ) async {
    final robot = await openPresets(tester);

    await robot.createExamPreset();
    await robot.choosePresetDraw(const UnansweredFirstExamDraw());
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

  testWidgets('says what the switch for definitions of terms does', (
    tester,
  ) async {
    final robot = await openPresets(
      tester,
      glossary: QuizAppFixtures.glossary(),
    );
    await robot.createExamPreset();
    final row = find.byKey(ExamPresetEditorPage.termDefinitionsSwitchKey);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    Finder inRow(String text) =>
        find.descendant(of: row, matching: find.text(text));

    expect(inRow('Definiciones de términos'), findsOne);
    expect(
      inRow('Toca un término subrayado para ver qué significa.'),
      findsOne,
    );

    await tester.tap(row);
    await tester.pumpAndSettle();

    expect(inRow('Los términos salen sin definiciones.'), findsOne);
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
      inRow(ExamPresetEditorPage.scoringRowKey, '+0 (Fallo),'),
      findsOneWidget,
      reason: 'An incorrect answer cannot add points.',
    );
  });

  testWidgets('a new preset starts with the official rules', (tester) async {
    final robot = await openPresets(tester);

    await robot.createExamPreset();

    expect(find.text('Cambiado'), findsNothing);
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

  group('when saving presets is Premium', () {
    late FakeEntitlementRepository entitlements;

    setUp(() {
      entitlements = FakeEntitlementRepository.closedAfterTest(
        policy: const FeaturePolicy(
          free: {Feature.customPreset: LockedFeatureRule()},
          grants: {
            Entitlement.premium: {Feature.customPreset: UnlimitedFeatureRule()},
          },
        ),
      );
    });

    Finder saveButton() => find.byKey(ExamPresetEditorPage.saveButtonKey);

    bool saved(String name) =>
        presetStore.presets.any((preset) => preset.name == name);

    testWidgets('a new one can be set up, and saving it asks for Premium', (
      tester,
    ) async {
      final robot = await openPresets(tester, entitlements: entitlements);
      await robot.createExamPreset();

      expect(find.text('Guardar tus propias plantillas es Premium.'), findsOne);
      expect(
        find.descendant(of: saveButton(), matching: find.byType(PremiumIcon)),
        findsOne,
      );

      await robot.savePreset(name: 'Mis fallos', questionCount: 20);
      await tester.pumpAndSettle();

      expect(find.text('Aprende sin límites'), findsOne);
      expect(find.text('Tus propias plantillas de simulacro'), findsOne);

      await tester.tapOutsideModal();

      // Still in the editor, as it was, and nothing saved.
      expect(find.byType(PremiumSheetView), findsNothing);
      expect(find.text('Mis fallos'), findsOne);
      expect(saved('Mis fallos'), isFalse);
    });

    testWidgets('a user with Premium sees its mark and saves at once', (
      tester,
    ) async {
      await entitlements.setOverride({Entitlement.premium});
      final robot = await openPresets(tester, entitlements: entitlements);
      await robot.createExamPreset();

      expect(
        find.descendant(of: saveButton(), matching: find.byType(PremiumIcon)),
        findsOne,
      );
      expect(
        find.text('Guardar tus propias plantillas es Premium.'),
        findsNothing,
      );

      await robot.savePreset(name: 'Mis fallos', questionCount: 20);
      await tester.pumpAndSettle();

      expect(find.byType(PremiumSheetView), findsNothing);
      expect(saved('Mis fallos'), isTrue);
    });

    testWidgets('buying Premium saves it', (tester) async {
      final robot = await openPresets(tester, entitlements: entitlements);
      await robot.createExamPreset();
      await robot.savePreset(name: 'Mis fallos', questionCount: 20);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(PremiumSheetView.buyButtonKey));
      await tester.pumpAndSettle();

      expect(saved('Mis fallos'), isTrue);
      expect(find.byType(ExamPresetEditorPage), findsNothing);
    });

    testWidgets('saving changes to one that exists asks for Premium too', (
      tester,
    ) async {
      final robot = await openPresets(tester, entitlements: entitlements);
      await robot.openExamPreset('penalty');

      expect(
        find.text('Guardar cambios en las plantillas es Premium.'),
        findsOne,
      );

      await robot.savePreset(name: 'Penalización');
      await tester.pumpAndSettle();

      expect(find.text('Aprende sin límites'), findsOne);
      expect(saved('Penalización'), isFalse);

      await tester.tap(find.byKey(PremiumSheetView.buyButtonKey));
      await tester.pumpAndSettle();

      expect(saved('Penalización'), isTrue);
    });

    testWidgets('deleting one needs nothing', (tester) async {
      final robot = await openPresets(tester, entitlements: entitlements);
      await robot.openExamPreset('penalty');

      await tester.tap(find.byKey(ExamPresetEditorPage.deleteButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ExamPresetEditorPage.confirmDeleteButtonKey));
      await tester.pumpAndSettle();

      expect(presetStore.presets, isEmpty);
      expect(find.byType(PremiumSheetView), findsNothing);
    });
  });
}
