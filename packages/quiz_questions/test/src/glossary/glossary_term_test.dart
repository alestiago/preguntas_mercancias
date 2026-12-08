import 'package:quiz_questions/quiz_questions.dart';
import 'package:test/test.dart';

void main() {
  test('keeps what it is given', () {
    final term = GlossaryTerm(
      id: 'epoc',
      term: 'EPOC',
      definition: 'Enfermedad pulmonar obstructiva crónica.',
      source: 'GOLD 2023',
      sourceUrl: Uri.parse('https://goldcopd.org'),
    );

    expect(term.id, 'epoc');
    expect(term.term, 'EPOC');
    expect(term.source, 'GOLD 2023');
    expect(term.sourceUrl, Uri.parse('https://goldcopd.org'));
  });

  test('supports value equality', () {
    GlossaryTerm build() =>
        GlossaryTerm(id: 'epoc', term: 'EPOC', definition: 'Definición.');

    expect(build(), build());
  });

  test('rejects blank fields', () {
    expect(
      () => GlossaryTerm(id: ' ', term: 'EPOC', definition: 'Definición.'),
      throwsArgumentError,
    );
    expect(
      () => GlossaryTerm(id: 'epoc', term: '', definition: 'Definición.'),
      throwsArgumentError,
    );
    expect(
      () => GlossaryTerm(id: 'epoc', term: 'EPOC', definition: '\n'),
      throwsArgumentError,
    );
  });

  test('lists its forms, the term first', () {
    final term = GlossaryTerm(
      id: 'upp',
      term: 'Úlcera por presión',
      definition: 'Definición.',
      aliases: ['úlceras por presión', 'UPP'],
    );

    expect(term.aliases, ['úlceras por presión', 'UPP']);
    expect(term.forms, ['Úlcera por presión', 'úlceras por presión', 'UPP']);
    expect(() => term.aliases.add('UPPs'), throwsUnsupportedError);
  });

  test('rejects a blank or repeated alias', () {
    for (final aliases in [
      [' '],
      ['EPOC'],
      ['enfermedad', 'enfermedad'],
    ]) {
      expect(
        () => GlossaryTerm(
          id: 'epoc',
          term: 'EPOC',
          definition: 'Definición.',
          aliases: aliases,
        ),
        throwsArgumentError,
        reason: '$aliases',
      );
    }
  });

  test('rejects a source link without a source to name it', () {
    expect(
      () => GlossaryTerm(
        id: 'epoc',
        term: 'EPOC',
        definition: 'Definición.',
        sourceUrl: Uri.parse('https://goldcopd.org'),
      ),
      throwsArgumentError,
    );
  });
}
