import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/practice/question_answer_presentation.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  test('seeded shuffle preserves canonical identities and answer texts', () {
    final question = buildQuestions().first;
    final presentation = QuestionAnswerPresentation.forSession(
      question,
      shuffleAnswers: true,
      random: Random(1),
    );

    expect(
      presentation.answers.map((answer) => answer.option).toSet(),
      QuestionOption.values.toSet(),
    );
    for (final answer in presentation.answers) {
      expect(answer, question.answerFor(answer.option));
    }
    expect(
      presentation.displayOptionFor(question.correctOption),
      isNot(question.correctOption),
    );
  });

  test('keeps positional questions in source order', () {
    final question = Question(
      code: '1A01003',
      section: '1A',
      prompt: 'Pregunta posicional',
      answers: buildQuestions().first.answers,
      correctOption: QuestionOption.d,
      reference: 'Norma',
      shuffleable: false,
    );
    final presentation = QuestionAnswerPresentation.forSession(
      question,
      shuffleAnswers: true,
      random: Random(1),
    );

    expect(
      presentation.answers.map((answer) => answer.option),
      QuestionOption.values,
    );
  });
}
