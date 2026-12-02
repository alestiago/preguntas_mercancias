import 'dart:convert';

import 'package:quiz_questions/quiz_questions.dart';
import 'package:test/test.dart';

const _manifest = QuestionBankManifest(
  id: 'bank',
  packageName: 'some_bank',
  edition: 'edition_1',
  sections: [
    QuestionSection(code: '1B'),
    QuestionSection(code: '1A'),
  ],
  exams: [],
);

void main() {
  QuestionBankLoader loaderFor(Map<String, Object?> files) {
    return QuestionBankLoader(
      manifest: _manifest,
      loadString: (key) async => jsonEncode(files[key]),
    );
  }

  const keyA = 'packages/some_bank/assets/edition_1_json/1A.json';
  const keyB = 'packages/some_bank/assets/edition_1_json/1B.json';

  test('loads every section in manifest order', () async {
    final catalog = await loaderFor({
      keyA: [_question('a1', '1A')],
      keyB: [_question('b1', '1B'), _question('b2', '1B')],
    }).loadCatalog();

    expect(catalog.bySection.keys, ['1B', '1A']);
    expect(catalog.questions.map((question) => question.code), [
      'b1',
      'b2',
      'a1',
    ]);
  });

  test('loads questions without a reference', () async {
    final catalog = await loaderFor({
      keyA: [_question('a1', '1A')],
      keyB: <Object?>[],
    }).loadCatalog();

    expect(catalog.questions.single.reference, isNull);
  });

  test('rejects malformed files', () async {
    await expectLater(
      loaderFor({keyA: <String, Object?>{}, keyB: <Object?>[]}).loadCatalog(),
      throwsFormatException,
    );
    await expectLater(
      loaderFor({
        keyA: ['text'],
        keyB: <Object?>[],
      }).loadCatalog(),
      throwsFormatException,
    );
  });

  test('rejects a question filed under another section', () async {
    await expectLater(
      loaderFor({
        keyA: [_question('b1', '1B')],
        keyB: <Object?>[],
      }).loadCatalog(),
      throwsFormatException,
    );
  });
}

Map<String, Object?> _question(String code, String section) {
  return {
    'code': code,
    'section': section,
    'prompt': 'Prompt',
    'answers': [
      for (final option in ['A', 'B', 'C', 'D'])
        {'option': option, 'text': 'Answer $option'},
    ],
    'correctOption': 'A',
  };
}
