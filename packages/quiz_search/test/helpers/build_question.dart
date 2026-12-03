import 'package:quiz_questions/quiz_questions.dart';

/// A valid question with [code], for tests. Every other field has a default.
Question buildQuestion(
  String code, {
  String section = '1A',
  String prompt = 'Enunciado',
  String firstAnswer = 'Respuesta A',
  String? reference = 'Ley 16/1987, art. 6',
  String? doctrinalReference,
  QuestionOption correctOption = QuestionOption.a,
  bool shuffleable = true,
}) {
  return Question(
    code: code,
    section: section,
    prompt: prompt,
    answers: [
      QuestionAnswer(option: QuestionOption.a, text: firstAnswer),
      const QuestionAnswer(option: QuestionOption.b, text: 'Respuesta B'),
      const QuestionAnswer(option: QuestionOption.c, text: 'Respuesta C'),
      const QuestionAnswer(option: QuestionOption.d, text: 'Respuesta D'),
    ],
    correctOption: correctOption,
    reference: reference,
    doctrinalReference: doctrinalReference,
    shuffleable: shuffleable,
  );
}
