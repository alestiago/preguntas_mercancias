import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

const _quick = ExamPreset(
  id: 'quick',
  name: 'Repaso rápido',
  questionCount: 10,
  feedback: ImmediateExamFeedback(),
);
const _long = ExamPreset(id: 'long', name: 'Largo', questionCount: 60);

void main() {
  late FakeExamPresetStore presetStore;

  setUp(() {
    presetStore = FakeExamPresetStore.closedAfterTest(
      defaultPresets: const [_quick, _long],
    );
  });

  Future<QuizAppRobot> openPresets(WidgetTester tester) async {
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      questionProgressStore: FakeQuestionProgressStore.closedAfterTest(),
      examPresetStore: presetStore,
    );
    final robot = QuizAppRobot(tester);
    await robot.openSettings();
    await robot.openExamPresets();
    return robot;
  }

  testWidgets('lists the official exam, locked, then the presets', (
    tester,
  ) async {
    await openPresets(tester);

    expect(find.text('Plantillas de simulacro'), findsOneWidget);
    expect(find.text('Examen oficial'), findsOneWidget);
    expect(find.textContaining('No se puede modificar.'), findsOneWidget);
    expect(find.text('Repaso rápido'), findsOneWidget);
    expect(find.text('10 preguntas · corrección al momento'), findsOneWidget);
    expect(find.text('Largo'), findsOneWidget);
  });

  testWidgets('edits a preset', (tester) async {
    final robot = await openPresets(tester);

    await robot.openExamPreset('long');
    expect(find.text('Editar plantilla'), findsOneWidget);
    await robot.savePreset(questionCount: 90, immediateFeedback: true);

    expect(
      presetStore.presets.last,
      const ExamPreset(
        id: 'long',
        name: 'Largo',
        questionCount: 90,
        feedback: ImmediateExamFeedback(),
      ),
    );
    expect(find.text('90 preguntas · corrección al momento'), findsOneWidget);
  });

  testWidgets('creates a preset named after its size when unnamed', (
    tester,
  ) async {
    final robot = await openPresets(tester);

    await robot.createExamPreset();
    await robot.savePreset(questionCount: 45);

    final created = presetStore.presets.last;
    expect(created.name, '45 preguntas');
    expect(created.questionCount, 45);
    expect(created.feedback, const EndOfExamFeedback());
    expect(find.text('45 preguntas'), findsOneWidget);
  });

  testWidgets('rejects a number of questions out of range', (tester) async {
    final robot = await openPresets(tester);

    await robot.createExamPreset();
    await robot.savePreset(questionCount: 0);

    expect(find.text('Escribe un número del 1 al 999.'), findsOneWidget);
    expect(presetStore.presets, [_quick, _long]);
  });

  testWidgets('deletes a preset after confirming', (tester) async {
    final robot = await openPresets(tester);

    await robot.openExamPreset('quick');
    await tester.tap(find.byKey(const ValueKey('exam-preset-delete-button')));
    await tester.pumpAndSettle();
    expect(find.text('¿Borrar «Repaso rápido»?'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('confirm-delete-exam-preset-button')),
    );
    await tester.pumpAndSettle();

    expect(presetStore.presets, [_long]);
    expect(find.text('Repaso rápido'), findsNothing);
  });

  testWidgets('restores the default presets after confirming', (tester) async {
    await presetStore.deletePreset('quick');
    await openPresets(tester);
    expect(find.text('Repaso rápido'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('exam-presets-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('exam-presets-restore-defaults-item')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('confirm-restore-exam-presets-button')),
    );
    await tester.pumpAndSettle();

    expect(presetStore.presets, [_long, _quick]);
    expect(find.text('Repaso rápido'), findsOneWidget);
    expect(find.text('Plantillas restauradas.'), findsOneWidget);
  });

  testWidgets('says when a change could not be saved', (tester) async {
    final robot = await openPresets(tester);
    presetStore.writeError = StateError('Write failed.');

    await robot.openExamPreset('long');
    await robot.savePreset(questionCount: 90);

    expect(find.text('No se pudo guardar el cambio.'), findsOneWidget);
    expect(find.text('Editar plantilla'), findsOneWidget);
  });
}
