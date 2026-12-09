import 'package:quiz_question_analysis/quiz_question_analysis.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  group('AnswerLengthAnalysis', () {
    final questions = [
      // Longest is the key.
      question('Q1', ['uno dos tres cuatro', 'uno', 'uno dos', 'tres']),
      // Longest is not the key.
      question('Q2', [
        'uno',
        'uno dos tres cuatro',
        'dos tres',
        'cuatro cinco',
      ]),
      // A tie for longest: left out.
      question('Q3', ['uno dos', 'tres cuatro', 'uno', 'dos']),
      // A meta option: left out.
      question('Q4', ['uno dos tres', 'b', 'c', 'Todas son correctas.']),
      // Asks for the false one, and its longest is the key.
      question('Q5', [
        'uno dos tres cuatro',
        'uno',
        'dos',
        'tres',
      ], prompt: 'Señale la opción INCORRECTA:'),
    ];

    test('counts how often the longest answer is the key, by polarity', () {
      final rows = proportionsOf(
        const AnswerLengthAnalysis(shortest: false).analyze(inputOf(questions)),
      );
      expect(rows['All']!.hits, 2);
      expect(rows['All']!.total, 3);
      expect(rows['Ask for the true one']!.total, 2);
      expect(rows['Ask for the false one']!.hits, 1);
      expect(rows['Clearly longest: All']!.total, 3);
      expect(rows['All']!.chance, 0.25);
    });

    test('counts the shortest answer too', () {
      final rows = proportionsOf(
        const AnswerLengthAnalysis(shortest: true).analyze(inputOf(questions)),
      );
      // Only Q2 has one shortest answer ("uno"), and it is the key.
      expect(rows['All']!.total, 1);
      expect(rows['All']!.hits, 1);
    });
  });

  group('MetaOptionAnalysis', () {
    test('counts how often each kind of meta option is the key', () {
      final section = const MetaOptionAnalysis().analyze(
        inputOf([
          question('Q1', ['a', 'b', 'c', 'Todas son correctas.'], key: 'D'),
          question('Q2', ['a', 'b', 'c', 'Todas son correctas.'], key: 'A'),
          question('Q3', ['a', 'b', 'c', 'Ninguna es correcta.'], key: 'B'),
          question('Q4', [
            'a',
            'b',
            'Las respuestas A y B son correctas.',
            'd',
          ], key: 'C'),
        ]),
      );
      final all = proportionsOf(section);
      final none = proportionsOf(section, table: 1);
      final combination = proportionsOf(section, table: 2);
      expect((all['All']!.hits, all['All']!.total), (1, 2));
      expect((none['All']!.hits, none['All']!.total), (0, 1));
      expect((combination['All']!.hits, combination['All']!.total), (1, 1));
    });
  });

  group('WordMarkerAnalysis', () {
    test('counts answers with the marker and the questions with only one', () {
      final section = const WordMarkerAnalysis(absoluteMarker).analyze(
        inputOf([
          question('Q1', ['Siempre.', 'b', 'c', 'd'], key: 'B'),
          question('Q2', ['Solo a veces.', 'Nunca.', 'c', 'd'], key: 'A'),
        ]),
      );
      final answers = proportionsOf(section);
      final onlyOne = proportionsOf(section, table: 1);
      expect((answers['All']!.hits, answers['All']!.total), (1, 3));
      expect(onlyOne['Only one answer has it: All']!.total, 1);
      expect(onlyOne['Only one answer has it: All']!.hits, 0);
    });
  });

  group('NumericMiddleAnalysis', () {
    test('ranks the key among numeric answers', () {
      final rows = proportionsOf(
        const NumericMiddleAnalysis().analyze(
          inputOf([
            question('Q1', [
              '6 meses.',
              '3 meses.',
              '12 meses.',
              '36 meses.',
            ], key: 'A'),
            question('Q2', [
              '1 hora.',
              '2 horas.',
              '8 horas.',
              '18 horas.',
            ], key: 'D'),
            question('Q3', ['Un día.', 'b', 'c', 'd']),
          ]),
        ),
      );
      expect(rows['Key is one of the two middle values']!.total, 2);
      expect(rows['Key is one of the two middle values']!.hits, 1);
      expect(rows['Key is the largest']!.hits, 1);
      expect(rows['Key is the smallest']!.hits, 0);
    });
  });

  group('NearDuplicateAnswersAnalysis', () {
    test('counts how often the key is in the one near-duplicate pair', () {
      final rows = proportionsOf(
        const NearDuplicateAnswersAnalysis().analyze(
          inputOf([
            question('Q1', [
              'Lo llena el cargador y lo vacía el porteador.',
              'Lo llena el porteador y lo vacía el destinatario.',
              'Una cosa muy distinta de todo lo demás.',
              'Otra respuesta sin relación alguna.',
            ], key: 'B'),
            question('Q2', ['a', 'b', 'c', 'd']),
          ]),
        ),
      );
      expect((rows['All']!.hits, rows['All']!.total), (1, 1));
      expect(rows['All']!.chance, 0.5);
    });
  });

  group('PromptOverlapAnalysis', () {
    test('counts the answer that repeats the most words of the prompt', () {
      final rows = proportionsOf(
        const PromptOverlapAnalysis().analyze(
          inputOf([
            question('Q1', [
              'La carta de porte firmada.',
              'Un seguro.',
              'Una factura.',
              'Nada.',
            ], prompt: '¿Qué documento acredita la carta de porte firmada?'),
          ]),
        ),
      );
      expect(rows['Repeats the most: All']!.hits, 1);
    });
  });

  group('KeyLetterAnalysis', () {
    test('counts each letter, also for fixed-order questions', () {
      final rows = proportionsOf(
        const KeyLetterAnalysis().analyze(
          inputOf([
            question('Q1', ['a', 'b', 'c', 'd'], key: 'D', shuffleable: false),
            question('Q2', ['a', 'b', 'c', 'd'], key: 'A'),
          ]),
        ),
      );
      expect(rows['All: D']!.hits, 1);
      expect(rows['Fixed order: D']!.hits, 1);
      expect(rows['Fixed order: D']!.total, 1);
      expect(rows['Can be shuffled: A']!.hits, 1);
    });
  });
}
