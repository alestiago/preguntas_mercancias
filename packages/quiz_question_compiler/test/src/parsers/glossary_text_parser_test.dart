import 'package:quiz_question_compiler/quiz_question_compiler.dart';
import 'package:test/test.dart';

const _source = '''
# A comment.

ID: epoc
TERMINO: EPOC
ALIAS: enfermedad pulmonar obstructiva crónica | Enfermedad Pulmonar Obstructiva Crónica
DEFINICION: Primer párrafo.
Segundo párrafo.
FUENTE: GOLD 2023
FUENTE_URL: https://goldcopd.org

ID: vih
TERMINO: VIH
DEFINICION: Virus de la inmunodeficiencia humana.
''';

void main() {
  const parser = GlossaryTextParser();

  test('reads every term with its aliases', () {
    final entries = parser.parse(_source);

    expect(entries.map((entry) => entry.term.id), ['epoc', 'vih']);
    final epoc = entries.first;
    expect(epoc.term.term, 'EPOC');
    expect(epoc.aliases, [
      'enfermedad pulmonar obstructiva crónica',
      'Enfermedad Pulmonar Obstructiva Crónica',
    ]);
    expect(epoc.forms.first, 'EPOC');
    expect(epoc.term.definition, 'Primer párrafo.\nSegundo párrafo.');
    expect(epoc.term.source, 'GOLD 2023');
    expect(epoc.term.sourceUrl, Uri.parse('https://goldcopd.org'));
    expect(entries.last.aliases, isEmpty);
    expect(entries.last.term.source, isNull);
  });

  test('reads an empty glossary', () {
    expect(parser.parse('# Nothing yet.\n'), isEmpty);
  });

  group('rejects', () {
    const valid = 'ID: epoc\nTERMINO: EPOC\nDEFINICION: Definición.\n';

    for (final (reason, source) in [
      ('an id that is not snake_case', valid.replaceFirst('epoc', 'Epoc')),
      ('a missing TERMINO', 'ID: epoc\nDEFINICION: Definición.\n'),
      ('a missing DEFINICION', 'ID: epoc\nTERMINO: EPOC\n'),
      ('a link without a source', '${valid}FUENTE_URL: https://goldcopd.org\n'),
      (
        'a link that is not https',
        '${valid}FUENTE: GOLD\nFUENTE_URL: http://goldcopd.org\n',
      ),
      ('a link that is not a URL', '${valid}FUENTE: GOLD\nFUENTE_URL: GOLD\n'),
      ('a repeated alias', '${valid}ALIAS: EPOC\n'),
      ('a repeated field', '${valid}TERMINO: Otra\n'),
      ('a duplicate id', '$valid\n$valid'),
      ('a line before any field', 'Texto suelto\n$valid'),
    ]) {
      test(reason, () {
        expect(() => parser.parse(source), throwsFormatException);
      });
    }
  });
}
