@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:quiz_questions/question_compiler.dart';
import 'package:test/test.dart';

const _section = QuestionSection(code: 'ENF');
const _manifest = QuestionBankManifest(
  id: 'bank',
  packageName: 'some_bank',
  edition: 'edition_1',
  sections: [_section],
  exams: [],
);

const _source = '''
COD: ONE-1
PREGUNTA: First
A: a
B: b
C: c
D: Todas son correctas
SOLUCION: D

COD: ONE-2
PREGUNTA: Second
A: a
B: b
C: c
D: d
SOLUCION: A
NORMA: Law 1
''';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('question_bank_compiler');
    addTearDown(() => root.deleteSync(recursive: true));
  });

  void write(String path, String content) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  test('compiles what the loader reads', () async {
    write(_manifest.sourceFilePath(_section), _source);
    write(_manifest.nonShuffleableCodesPath, '# comment\n\nONE-1\n');

    final compilation = await compileQuestionBank(
      _manifest,
      rootDirectory: root,
    );
    final catalog = await QuestionBankLoader(
      manifest: _manifest,
      loadString: (key) =>
          File('${root.path}/${key.replaceFirst('packages/some_bank/', '')}')
              .readAsString(),
    ).loadCatalog();

    expect(compilation.questionCounts.values, [2]);
    expect(compilation.unmatchedCodes, isEmpty);
    expect(catalog.bySection.keys, ['ENF']);
    expect(catalog.byCode['ONE-1']!.shuffleable, isFalse);
    expect(catalog.byCode['ONE-1']!.reference, isNull);
    expect(catalog.byCode['ONE-2']!.shuffleable, isTrue);
    expect(catalog.byCode['ONE-2']!.reference, 'Law 1');
  });

  test('leaves out absent fields', () async {
    write(_manifest.sourceFilePath(_section), _source);

    await compileQuestionBank(_manifest, rootDirectory: root);

    final json = jsonDecode(
      File('${root.path}/${_manifest.outputFilePath(_section)}')
          .readAsStringSync(),
    ) as List<Object?>;
    expect((json.first! as Map).keys, isNot(contains('reference')));
  });

  test('reports codes that match no question', () async {
    write(_manifest.sourceFilePath(_section), _source);
    write(_manifest.nonShuffleableCodesPath, 'TYPO\nONE-1\n');

    final compilation = await compileQuestionBank(
      _manifest,
      rootDirectory: root,
    );

    expect(compilation.unmatchedCodes, ['TYPO']);
  });

  test('fails when a source is missing', () async {
    await expectLater(
      compileQuestionBank(_manifest, rootDirectory: root),
      throwsA(isA<FileSystemException>()),
    );
  });
}
