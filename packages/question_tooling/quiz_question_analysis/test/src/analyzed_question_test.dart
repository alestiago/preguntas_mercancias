import 'package:quiz_question_analysis/quiz_question_analysis.dart';
import 'package:quiz_question_compiler/quiz_question_compiler.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  group('PolarityLabels', () {
    test('parses codes and polarities, skipping comments', () {
      final labels = PolarityLabels.parse(
        '# A comment.\n\nQ1 negative\nQ2   positive\n',
      );
      expect(labels.labelOf('Q1'), QuestionPolarity.negative);
      expect(labels.labelOf('Q2'), QuestionPolarity.positive);
      expect(labels.labelOf('Q3'), isNull);
    });

    test('rejects a malformed line or a repeated code', () {
      expect(() => PolarityLabels.parse('Q1 maybe'), throwsFormatException);
      expect(() => PolarityLabels.parse('Q1'), throwsFormatException);
      expect(
        () => PolarityLabels.parse('Q1 negative\nQ1 positive'),
        throwsFormatException,
      );
    });
  });

  group('AnalyzedQuestion', () {
    test('takes the polarity of a label over the wording', () {
      final item = question('Q1', [
        'a',
        'b',
        'c',
        'd',
      ], prompt: '¿A qué cantidad no puede ser inferior el capital?');
      final unlabelled = AnalyzedQuestion(
        item,
        polarityLabels: PolarityLabels.empty,
      );
      final labelled = AnalyzedQuestion(
        item,
        polarityLabels: PolarityLabels.parse('Q1 positive'),
      );

      expect(unlabelled.polarity, QuestionPolarity.negative);
      expect(unlabelled.needsPolarityReview, isTrue);
      expect(labelled.polarity, QuestionPolarity.positive);
      expect(labelled.needsPolarityReview, isFalse);
    });

    test('takes uncertain wording as positive until reviewed', () {
      final analyzed = AnalyzedQuestion(
        question('Q1', [
          'a',
          'b',
          'c',
          'd',
        ], prompt: 'Si no hay pacto, ¿quién?'),
        polarityLabels: PolarityLabels.empty,
      );
      expect(analyzed.polarity, QuestionPolarity.positive);
      expect(analyzed.needsPolarityReview, isTrue);
    });

    test('finds meta options', () {
      final analyzed = AnalyzedQuestion(
        question('Q1', ['a', 'b', 'c', 'Todas son correctas.']),
        polarityLabels: PolarityLabels.empty,
      );
      expect(analyzed.metaOptions, {QuestionOption.d: MetaOption.allCorrect});
    });

    test('finds the longest and shortest answer, with their margin', () {
      final analyzed = AnalyzedQuestion(
        question('Q1', [
          'uno dos',
          'uno dos tres',
          'uno',
          'uno dos tres cuatro',
        ]),
        polarityLabels: PolarityLabels.empty,
      );
      expect(analyzed.extremeOption()?.option, QuestionOption.d);
      expect(analyzed.extremeOption()?.margin, closeTo(1 / 3, 1e-9));
      expect(analyzed.extremeOption(shortest: true)?.option, QuestionOption.c);
      expect(analyzed.extremeOption(shortest: true)?.margin, 0.5);
    });

    test('has no extreme answer on a tie', () {
      final analyzed = AnalyzedQuestion(
        question('Q1', ['uno dos', 'tres cuatro', 'uno', 'cinco']),
        polarityLabels: PolarityLabels.empty,
      );
      expect(analyzed.extremeOption(), isNull);
      expect(analyzed.extremeOption(shortest: true), isNull);
    });
  });
}
