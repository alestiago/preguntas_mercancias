import 'package:quiz_question_compiler/quiz_question_compiler.dart';
import 'package:test/test.dart';

GlossaryEntry _entry(
  String id,
  String term, [
  List<String> aliases = const [],
]) {
  return GlossaryEntry(
    term: GlossaryTerm(id: id, term: term, definition: 'Definición.'),
    aliases: aliases,
  );
}

/// The words of [text] that [matcher] links, with their term ids.
List<(String, String)> _linked(GlossaryMatcher matcher, String text) => [
  for (final term in matcher.termsIn(text))
    (term.termId, text.substring(term.start, term.end)),
];

void main() {
  final matcher = GlossaryMatcher([
    _entry('epoc', 'EPOC', ['enfermedad pulmonar obstructiva crónica']),
    _entry('erc', 'ERC'),
    _entry('glasgow', 'Escala de coma de Glasgow', ['Glasgow']),
    _entry('upp', 'Úlcera por presión', ['úlceras por presión', 'UPP']),
  ]);

  test('links terms by their text and aliases, in order', () {
    expect(_linked(matcher, 'Pacientes con UPP y EPOC, según la ERC.'), [
      ('upp', 'UPP'),
      ('epoc', 'EPOC'),
      ('erc', 'ERC'),
    ]);
  });

  test('matches whole words only', () {
    expect(_linked(matcher, 'La CPRE y la ERCP no son la EPOCA.'), isEmpty);
  });

  test('matches acronyms exactly', () {
    expect(_linked(matcher, 'La epoc y la Epoc no son siglas.'), isEmpty);
  });

  test('ignores case in other forms but keeps accents', () {
    expect(
      _linked(
        matcher,
        'Úlceras por presión. Enfermedad Pulmonar Obstructiva Crónica.',
      ),
      [
        ('upp', 'Úlceras por presión'),
        ('epoc', 'Enfermedad Pulmonar Obstructiva Crónica'),
      ],
    );
    expect(_linked(matcher, 'Ulceras por presion.'), isEmpty);
  });

  test('treats a line break like a space', () {
    expect(_linked(matcher, 'la escala de coma\nde Glasgow'), [
      ('glasgow', 'escala de coma\nde Glasgow'),
    ]);
  });

  test('prefers the longest form', () {
    expect(_linked(matcher, 'En la Escala de coma de Glasgow, …'), [
      ('glasgow', 'Escala de coma de Glasgow'),
    ]);
  });

  test('links only the first appearance of each term', () {
    final text = 'Con EPOC y sin EPOC. La escala de coma de Glasgow y Glasgow.';

    expect(_linked(matcher, text), [
      ('epoc', 'EPOC'),
      ('glasgow', 'escala de coma de Glasgow'),
    ]);
    expect(matcher.termsIn(text).first.start, 4);
  });

  test('links nothing without a glossary', () {
    expect(GlossaryMatcher(const []).termsIn('EPOC'), isEmpty);
  });

  test('rejects a form that belongs to several terms', () {
    expect(
      () => GlossaryMatcher([
        _entry('consejo_europeo_resucitacion', 'ERC'),
        _entry('enfermedad_renal_cronica', 'Enfermedad renal crónica', ['ERC']),
      ]),
      throwsFormatException,
    );
  });

  test('rejects a form that does not start and end with a word', () {
    expect(
      () => GlossaryMatcher([
        _entry('erc', 'ERC', ['(ERC)']),
      ]),
      throwsFormatException,
    );
  });
}
