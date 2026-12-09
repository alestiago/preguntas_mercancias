import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/practice/session/question_answer_presentation.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  test('seeded shuffle preserves canonical identities and answer texts', () {
    final question = QuizAppFixtures.questions().first;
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
      answers: QuizAppFixtures.questions().first.answers,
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

  test('rebuilds the order a paused simulacro showed', () {
    final question = QuizAppFixtures.questions().first;
    const savedOrder = [
      QuestionOption.d,
      QuestionOption.b,
      QuestionOption.a,
      QuestionOption.c,
    ];

    final presentation = QuestionAnswerPresentation.inSavedOrder(
      question,
      savedOrder,
    )!;

    expect(presentation.answers.map((answer) => answer.option), savedOrder);
  });

  test('ignores a saved order that no longer fits the question', () {
    final question = QuizAppFixtures.questions().first;

    expect(
      QuestionAnswerPresentation.inSavedOrder(question, const [
        QuestionOption.a,
        QuestionOption.b,
      ]),
      isNull,
    );
    expect(
      QuestionAnswerPresentation.inSavedOrder(question, const [
        QuestionOption.a,
        QuestionOption.a,
        QuestionOption.b,
        QuestionOption.c,
      ]),
      isNull,
    );
  });
}
