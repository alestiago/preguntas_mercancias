import 'package:quiz_question_analysis/quiz_question_analysis.dart';
import 'package:quiz_question_compiler/quiz_question_compiler.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

List<List<String>> _rowsOf(ReportSection section, {int table = 0}) =>
    section.blocks.whereType<CountTable>().toList()[table].rows;

String _textOf(ReportSection section) => section.blocks
    .whereType<ReportText>()
    .map((block) => block.markdown)
    .join('\n');

void main() {
  group('PolarityAnalysis', () {
    test('counts the questions that ask for the false one', () {
      final section = const PolarityAnalysis().analyze(
        inputOf([
          question('Q1', ['a', 'b', 'c', 'd'], prompt: 'Señale la INCORRECTA:'),
          question('Q2', [
            'a',
            'b',
            'c',
            'd',
          ], prompt: 'Si no hay pacto, ¿qué?'),
          question('Q3', ['a', 'b', 'c', 'd']),
        ], labels: PolarityLabels.parse('Q2 positive')),
      );
      expect(_textOf(section), contains('1 of 3 questions'));
      expect(_rowsOf(section).last, ['Still to review', '1']);
    });
  });

  group('CitedSourcesAnalysis', () {
    test('reads the laws of a reference, without articles', () {
      expect(
        CitedSourcesAnalysis.referencedSources(
          'RD 1211/1990, art. 6; Ley 16/1987, art. 22',
        ),
        ['RD 1211/1990', 'Ley 16/1987'],
      );
      expect(
        CitedSourcesAnalysis.referencedSources('Código Civil, art. 1544'),
        ['Código Civil'],
      );
      expect(
        CitedSourcesAnalysis.referencedSources('OM FOM/2861/2012, art. 3'),
        ['OM FOM 2861/2012'],
      );
    });

    test('writes each law one way', () {
      expect(
        CitedSourcesAnalysis.referencedSources(
          'Reglamento Comunitario (CE) 561/2006, art. 4',
        ),
        ['Reglamento (CE) 561/2006'],
      );
      expect(
        CitedSourcesAnalysis.normalizeSource('Real Decreto 1211/1990'),
        'RD 1211/1990',
      );
      expect(
        CitedSourcesAnalysis.normalizeSource('Reglamento (CE) nº 561/2006'),
        'Reglamento (CE) 561/2006',
      );
    });

    test('ranks sources by the questions that cite them', () {
      final section = const CitedSourcesAnalysis().analyze(
        inputOf([
          question('Q1', [
            'a',
            'b',
            'c',
            'd',
          ], reference: 'Ley 16/1987, art. 1'),
          question('Q2', [
            'a',
            'b',
            'c',
            'd',
          ], reference: 'Ley 16/1987, art. 2'),
          question('Q3', ['a', 'b', 'c', 'd'], reference: 'RD 1/2000, art. 2'),
        ]),
      );
      expect(_rowsOf(section).first, ['Ley 16/1987', '2', '66.7%', '66.7%']);
    });
  });

  group('NamedAuthorsAnalysis', () {
    test('lists what follows "según" and capitalised names', () {
      final section = const NamedAuthorsAnalysis().analyze(
        inputOf([
          question('Q1', [
            'a',
            'b',
            'c',
            'd',
          ], prompt: 'Según Marjory Gordon, ¿qué es un patrón funcional?'),
          question(
            'Q2',
            ['a', 'b', 'c', 'd'],
            prompt:
                'Elige la opción INCORRECTA. Las ideas de Virginia Henderson:',
          ),
        ]),
      );
      expect(_rowsOf(section).first.take(2), ['Marjory Gordon', '1']);
      final names = _rowsOf(section, table: 1).map((row) => row.first);
      expect(names, contains('Virginia Henderson'));
      expect(names, isNot(contains('INCORRECTA. Las')));
    });
  });

  group('GlossaryCoverageAnalysis', () {
    test('ranks terms by the questions that contain them', () {
      final input = BankAnalysisInput(
        manifest: testManifest,
        glossary: Glossary([
          GlossaryTerm(
            id: 'porte',
            term: 'Carta de porte',
            definition: 'Un documento.',
          ),
        ]),
        questions: [
          AnalyzedQuestion(
            Question(
              code: 'Q1',
              section: testSection.code,
              prompt: 'La carta de porte',
              answers: [
                for (final option in QuestionOption.values)
                  QuestionAnswer(option: option, text: option.code),
              ],
              correctOption: QuestionOption.a,
              promptTerms: const [
                QuestionTerm(termId: 'porte', start: 3, end: 17),
              ],
            ),
            polarityLabels: PolarityLabels.empty,
          ),
          AnalyzedQuestion(
            question('Q2', ['a', 'b', 'c', 'd']),
            polarityLabels: PolarityLabels.empty,
          ),
        ],
      );
      final section = const GlossaryCoverageAnalysis().analyze(input);
      expect(_rowsOf(section).single, ['Carta de porte', '1', '50.0%']);
      expect(_textOf(section), contains('1 of 2 questions (50.0%)'));
    });
  });

  group('KeyQuantitiesAnalysis', () {
    test('counts quantities in keys and in wrong answers', () {
      final section = const KeyQuantitiesAnalysis().analyze(
        inputOf([
          question('Q1', ['15 días.', '30 días.', 'c', 'd']),
          question('Q2', ['En 15 días.', 'b', '10 días.', 'd']),
        ]),
      );
      expect(_rowsOf(section).first.take(4), ['15 días', '2', '0', 'S1']);
    });
  });

  group('SectionWeightAnalysis', () {
    test('gives the share of each section', () {
      final section = const SectionWeightAnalysis().analyze(
        inputOf([
          question('Q1', ['a', 'b', 'c', 'd']),
        ]),
      );
      expect(_rowsOf(section).single, ['S1 Section one', '1', '100.0%']);
    });
  });

  group('GuessingAnalysis', () {
    test('advises answering when wrong answers subtract nothing', () {
      final section = const GuessingAnalysis().analyze(inputOf([]));
      expect(_rowsOf(section).first, [
        'simulacro',
        '4',
        '0.25',
        'Always answer',
      ]);
    });
  });
}
