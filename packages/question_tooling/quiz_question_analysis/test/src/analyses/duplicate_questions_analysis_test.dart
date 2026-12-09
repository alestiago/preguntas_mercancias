import 'package:quiz_question_analysis/quiz_question_analysis.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  const prompt = '¿Qué debe conseguir un plan de mantenimiento de la flota?';
  final family = [
    question('Q1', [
      'Disminuir las averías imprevistas.',
      'Reducir las infracciones.',
      'Mejorar la formación.',
      'Todas las respuestas son correctas',
    ], prompt: prompt),
    question(
      'Q2',
      [
        'Reducir las infracciones.',
        'Optimizar el uso de la flota.',
        'Mejorar la formación.',
        'Todas las respuestas son correctas',
      ],
      prompt: prompt,
      key: 'B',
    ),
  ];

  group('SimilarQuestionPair', () {
    test('pairs questions with the same prompt and shared answers', () {
      final pairs = SimilarQuestionPair.findIn([
        ...family,
        question('Q3', ['a', 'b', 'c', 'd'], prompt: prompt),
      ]);
      expect(pairs, hasLength(1));
      expect(pairs.single.sameKey, isFalse);
      expect(pairs.single.differsInDetail, isFalse);
    });

    test('tells apart question words', () {
      final pairs = SimilarQuestionPair.findIn([
        question('Q1', [
          'a',
          'b',
          'c',
          'd',
        ], prompt: '¿Dónde se instala el tacógrafo del vehículo?'),
        question('Q2', [
          'a',
          'b',
          'c',
          'd',
        ], prompt: '¿Cuándo se instala el tacógrafo del vehículo?'),
      ]);
      expect(pairs, isEmpty);
    });

    test('flags the same four answers with a different key', () {
      final pairs = SimilarQuestionPair.findIn([
        question('Q1', [
          'Anual.',
          'Bienal.',
          'Semestral.',
          'Exentos.',
        ], prompt: '¿Con qué frecuencia pasa la ITV un camión de diez años?'),
        question(
          'Q2',
          ['Anual.', 'Bienal.', 'Semestral.', 'Exentos.'],
          prompt: '¿Con qué frecuencia pasa la ITV un camión de dos años?',
          key: 'B',
        ),
      ]);
      expect(pairs.single.differsInDetail, isTrue);
    });
  });

  group('DuplicateQuestionsAnalysis', () {
    test('lists repeats with the same key', () {
      final section = const DuplicateQuestionsAnalysis().analyze(
        inputOf([
          question('Q1', ['Tenedor.', 'b', 'c', 'd'], prompt: prompt),
          question('Q2', ['Tenedor.', 'b', 'x', 'y'], prompt: prompt),
        ]),
      );
      final sameKey = section.blocks.whereType<CountTable>().last.rows;
      expect(sameKey.single.first, 'Q1 · Q2');
    });
  });

  group('QuestionFamilyAnalysis', () {
    test('compares answers that recur in the family with unique ones', () {
      final rows = proportionsOf(
        const QuestionFamilyAnalysis().analyze(inputOf(family)),
      );
      // Recurring: infracciones, formación, todas (in both) = 6 answers, no key.
      final recurring = rows['Recurs in another question of the family']!;
      expect((recurring.hits, recurring.total), (0, 6));
      // Unique: averías (key of Q1) and optimizar (key of Q2).
      final unique = rows['Appears in only one question of the family']!;
      expect((unique.hits, unique.total), (2, 2));
    });
  });
}
