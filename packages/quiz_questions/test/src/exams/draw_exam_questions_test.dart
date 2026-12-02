import 'dart:math';

import 'package:quiz_questions/quiz_questions.dart';
import 'package:test/test.dart';

const _exam = ExamSpecification(id: 'exam', questionCount: 30);
const _sections = ['1A', '1B', '1C', '1D', '1E', '1F', '1G', '1H'];

void main() {
  group('drawExamQuestions', () {
    test('balances the questions across sections', () {
      final questions = _questionsBySection(questionCountBySection: 8);

      final examQuestions = drawExamQuestions(
        _exam,
        QuestionCatalog(questions),
        random: Random(1),
      );

      expect(examQuestions, hasLength(30));
      expect(
        examQuestions.map((question) => question.code).toSet(),
        hasLength(30),
      );

      final questionCountBySection = _questionCountBySection(examQuestions);

      expect(questionCountBySection.keys, unorderedEquals(_sections));
      expect(
        questionCountBySection.values.where((count) => count == 4),
        hasLength(6),
      );
      expect(
        questionCountBySection.values.where((count) => count == 3),
        hasLength(2),
      );
    });

    test('draws the number of questions of the exam', () {
      final catalog = QuestionCatalog(
        _questionsBySection(questionCountBySection: 8),
      );

      for (final questionCount in [1, 10, 64]) {
        expect(
          drawExamQuestions(
            ExamSpecification(id: 'exam', questionCount: questionCount),
            catalog,
          ),
          hasLength(questionCount),
        );
      }
    });

    test('draws from a bank with one section', () {
      final examQuestions = drawExamQuestions(
        _exam,
        QuestionCatalog([
          for (var number = 1; number <= 40; number += 1)
            _question(section: 'ENF', questionNumber: number),
        ]),
      );

      expect(examQuestions, hasLength(30));
    });

    test('draws every question when the bank is smaller than the exam', () {
      expect(
        drawExamQuestions(
          _exam,
          QuestionCatalog(_questionsBySection(questionCountBySection: 1)),
        ),
        hasLength(8),
      );
      expect(drawExamQuestions(_exam, QuestionCatalog(const [])), isEmpty);
    });

    test('tops up from other sections when a section has fewer questions', () {
      final questions = _questionsBySection(
        questionCountBySection: 8,
        overrides: const {'1A': 1},
      );

      final examQuestions = drawExamQuestions(
        _exam,
        QuestionCatalog(questions),
        random: Random(1),
      );

      expect(examQuestions, hasLength(30));
      expect(
        examQuestions.map((question) => question.code).toSet(),
        hasLength(30),
      );
      expect(
        examQuestions.where((question) => question.section == '1A'),
        hasLength(1),
      );
    });
  });
}

Map<String, int> _questionCountBySection(List<Question> questions) {
  final questionCountBySection = <String, int>{};
  for (final question in questions) {
    questionCountBySection.update(
      question.section,
      (count) => count + 1,
      ifAbsent: () => 1,
    );
  }

  return questionCountBySection;
}

List<Question> _questionsBySection({
  required int questionCountBySection,
  Map<String, int> overrides = const {},
}) {
  return [
    for (final section in _sections)
      for (
        var questionNumber = 1;
        questionNumber <= (overrides[section] ?? questionCountBySection);
        questionNumber += 1
      )
        _question(section: section, questionNumber: questionNumber),
  ];
}

Question _question({required String section, required int questionNumber}) {
  return Question(
    code: '$section${questionNumber.toString().padLeft(5, '0')}',
    section: section,
    prompt: '$section pregunta $questionNumber',
    answers: const [
      QuestionAnswer(option: QuestionOption.a, text: 'Respuesta A'),
      QuestionAnswer(option: QuestionOption.b, text: 'Respuesta B'),
      QuestionAnswer(option: QuestionOption.c, text: 'Respuesta C'),
      QuestionAnswer(option: QuestionOption.d, text: 'Respuesta D'),
    ],
    correctOption: QuestionOption.a,
  );
}
