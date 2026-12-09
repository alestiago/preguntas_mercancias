import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

QuestionBankManifest _bankWith(List<ExamPreset> presets) {
  return QuestionBankManifest(
    id: QuizAppFixtures.questionBank.id,
    packageName: QuizAppFixtures.questionBank.packageName,
    edition: QuizAppFixtures.questionBank.edition,
    sections: QuizAppFixtures.questionBank.sections,
    exams: QuizAppFixtures.questionBank.exams,
    defaultExamPresets: presets,
  );
}

void main() {
  test('offers the first exam of the bank', () {
    expect(QuizAppFixtures.configuration.mainExam, QuizAppFixtures.exam);
  });

  test('accepts built-in presets with their own ids', () {
    final configuration = QuizAppFixtures.buildConfiguration(
      questionBank: _bankWith(const [
        ExamPreset(id: 'quick', name: 'Rápido', questionCount: 10),
        ExamPreset(id: 'long', name: 'Largo', questionCount: 60),
      ]),
    );

    expect(configuration.questionBank.defaultExamPresets, hasLength(2));
  });

  group('rejects built-in presets whose ids', () {
    test('repeat', () {
      expect(
        () => QuizAppFixtures.buildConfiguration(
          questionBank: _bankWith(const [
            ExamPreset(id: 'quick', name: 'Rápido', questionCount: 10),
            ExamPreset(id: 'quick', name: 'Otro', questionCount: 20),
          ]),
        ),
        throwsAssertionError,
      );
    });

    test('equal an exam id', () {
      expect(
        () => QuizAppFixtures.buildConfiguration(
          questionBank: _bankWith([
            ExamPreset(
              id: QuizAppFixtures.exam.id,
              name: 'Igual',
              questionCount: 10,
            ),
          ]),
        ),
        throwsAssertionError,
      );
    });

    test('look like a preset of the user', () {
      expect(
        () => QuizAppFixtures.buildConfiguration(
          questionBank: _bankWith(const [
            ExamPreset(id: 'custom-1', name: 'Mía', questionCount: 10),
          ]),
        ),
        throwsAssertionError,
      );
    });
  });

  group('study tips', () {
    StudyTip tip(String id) => StudyTip(
      id: id,
      kind: StudyTipKind.trick,
      title: 'Título',
      body: 'Cuerpo',
      evidence: 'Datos',
      illustration: const SizedBox(),
    );

    testWidgets('are none unless the app gives them', (tester) async {
      final tips = await tester.readLocalized(
        QuizAppFixtures.configuration,
        QuizAppFixtures.configuration.studyTips,
      );

      expect(tips, isEmpty);
    });

    testWidgets('are built under the app\'s localizations', (tester) async {
      final configuration = QuizAppFixtures.buildConfiguration(
        studyTips: [tip('one'), tip('two')],
      );

      final tips = await tester.readLocalized(
        configuration,
        configuration.studyTips,
      );

      expect(tips.map((tip) => tip.id), ['one', 'two']);
    });
  });
}
