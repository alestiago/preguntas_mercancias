import 'dart:io';

import 'package:test/test.dart';

const _directory = 'assets/enfermero_231130';
const _labels = ['COD', 'PREGUNTA', 'A', 'B', 'C', 'D', 'SOLUCION'];

void main() {
  final records = File('$_directory/ENF.txt')
      .readAsStringSync()
      .trimRight()
      .split('\n\n')
      .map(_parse)
      .toList();
  final codes = [for (final record in records) record['COD']];

  test('has every official question, in order', () {
    expect(codes, [
      for (var number = 1; number <= 540; number++)
        'ENF23-${number.toString().padLeft(3, '0')}',
    ]);
  });

  test('every record has exactly the expected non-blank fields', () {
    for (final record in records) {
      expect(record.keys, _labels, reason: '${record['COD']}');
      for (final value in record.values) {
        expect(value.trim(), isNotEmpty, reason: '${record['COD']}');
      }
    }
  });

  test('every answer is one of the four options, all distinct', () {
    for (final record in records) {
      expect(
        record['SOLUCION'],
        isIn(['A', 'B', 'C', 'D']),
        reason: '${record['COD']}',
      );
      expect(
        {record['A'], record['B'], record['C'], record['D']},
        hasLength(4),
        reason: '${record['COD']}',
      );
    }
  });

  test('no page header or footer leaked into the text', () {
    final leak = RegExp(
      r'Página \d+ de|verifica_doc|Listado de preguntas|Respuesta Correcta',
    );
    for (final record in records) {
      expect(record.values.join(' '), isNot(contains(leak)));
    }
  });

  test('non-shuffleable codes are unique and exist', () {
    final overrides = File('$_directory/non_shuffleable.txt')
        .readAsLinesSync()
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty && !line.startsWith('#'))
        .toList();

    expect(overrides, isNotEmpty);
    expect(overrides.toSet(), hasLength(overrides.length));
    expect(codes, containsAll(overrides));
  });
}

Map<String, String> _parse(String record) {
  final fields = <String, String>{};
  for (final line in record.split('\n')) {
    final separator = line.indexOf(': ');
    if (separator < 0) {
      throw FormatException('Line without a field label: $line');
    }
    fields[line.substring(0, separator)] = line.substring(separator + 2);
  }
  return fields;
}
