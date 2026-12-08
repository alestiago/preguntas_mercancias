import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/glossary/glossary_alphabet.dart';
import 'package:quiz_questions/quiz_questions.dart';

GlossaryTerm _term(String term) => GlossaryTerm(
  id: term.toLowerCase().replaceAll(RegExp('[^a-z0-9ñúé]+'), '_'),
  term: term,
  definition: 'Definición.',
);

Map<String, List<String>> _lettersOf(List<String> terms) => {
  for (final letter in glossaryAlphabet(Glossary(terms.map(_term))))
    letter.letter: [for (final term in letter.terms) term.term],
};

void main() {
  test('groups terms by letter, in alphabetical order', () {
    expect(_lettersOf(['VIH', 'EPOC', 'ERC', 'Anemia']), {
      'A': ['Anemia'],
      'E': ['EPOC', 'ERC'],
      'V': ['VIH'],
    });
  });

  test('ignores accents and case', () {
    expect(_lettersOf(['Úlcera por presión', 'urticaria', 'Escala']), {
      'E': ['Escala'],
      'U': ['Úlcera por presión', 'urticaria'],
    });
  });

  test('puts ñ after every other n', () {
    expect(_lettersOf(['ñandú', 'Nutrición', 'nausea']), {
      'N': ['nausea', 'Nutrición'],
      'Ñ': ['ñandú'],
    });
  });

  test('puts terms that start with a digit or a symbol under #, first', () {
    expect(
      glossaryAlphabet(Glossary([_term('Anemia'), _term('5-HT')])).first,
      GlossaryLetter(letter: '#', terms: [_term('5-HT')]),
    );
  });

  test('is empty for an empty glossary', () {
    expect(glossaryAlphabet(Glossary.empty), isEmpty);
  });
}
