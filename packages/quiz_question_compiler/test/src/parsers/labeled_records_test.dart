import 'package:quiz_question_compiler/src/parsers/labeled_records.dart';
import 'package:test/test.dart';

List<Map<String, String>> _read(String source) => readLabeledRecords(
  source,
  labels: const ['ID', 'TEXT', 'TEXT_URL'],
  startLabel: 'ID',
);

void main() {
  group('readLabeledRecords', () {
    test('starts a record at each start label', () {
      expect(_read('ID: 1\nTEXT: one\n\nID: 2\nTEXT: two\n'), [
        {'ID': '1', 'TEXT': 'one'},
        {'ID': '2', 'TEXT': 'two'},
      ]);
    });

    test('continues the previous field on a new line', () {
      expect(_read('ID: 1\nTEXT: first\n  second  \nthird\n'), [
        {'ID': '1', 'TEXT': 'first\nsecond\nthird'},
      ]);
    });

    test('takes a continuation as the value of an empty field', () {
      expect(_read('ID: 1\nTEXT:\nthe value\n'), [
        {'ID': '1', 'TEXT': 'the value'},
      ]);
    });

    test('tells apart labels that start alike', () {
      expect(_read('ID: 1\nTEXT: name\nTEXT_URL: https://example.com\n'), [
        {'ID': '1', 'TEXT': 'name', 'TEXT_URL': 'https://example.com'},
      ]);
    });

    test('skips blank lines and comments, and trims values', () {
      expect(_read('# A comment.\n\n  ID:   1  \n# Another.\nTEXT: one\n'), [
        {'ID': '1', 'TEXT': 'one'},
      ]);
    });

    test('reads nothing from an empty source', () {
      expect(_read('# Nothing yet.\n'), isEmpty);
    });

    test('rejects a line before any field', () {
      expect(() => _read('loose text\nID: 1\n'), throwsFormatException);
    });

    test('rejects a field repeated within one record', () {
      expect(
        () => _read('ID: 1\nTEXT: one\nTEXT: again\n'),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            allOf(contains('TEXT'), contains('ID: 1')),
          ),
        ),
      );
    });
  });

  test('readContentLines skips blank lines and comments', () {
    expect(readContentLines('# Codes.\n\n  ONE-1 \nONE-2\n#ONE-3\n'), [
      'ONE-1',
      'ONE-2',
    ]);
  });
}
