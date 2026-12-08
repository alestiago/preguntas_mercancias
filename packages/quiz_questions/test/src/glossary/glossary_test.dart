import 'package:quiz_questions/quiz_questions.dart';
import 'package:test/test.dart';

GlossaryTerm _term(String id) =>
    GlossaryTerm(id: id, term: id.toUpperCase(), definition: 'Definición.');

void main() {
  test('finds terms by id', () {
    final glossary = Glossary([_term('epoc'), _term('vih')]);

    expect(glossary.termOf('vih'), _term('vih'));
    expect(glossary.termOf('rcp'), isNull);
    expect(glossary.terms, [_term('epoc'), _term('vih')]);
  });

  test('is empty for a bank without a glossary', () {
    expect(Glossary.empty.terms, isEmpty);
    expect(Glossary.empty.termOf('epoc'), isNull);
  });

  test('rejects two terms with one id', () {
    expect(() => Glossary([_term('epoc'), _term('epoc')]), throwsArgumentError);
  });
}
