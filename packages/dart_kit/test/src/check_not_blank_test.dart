import 'package:dart_kit/dart_kit.dart';
import 'package:test/test.dart';

void main() {
  test('returns text that says something', () {
    expect(checkNotBlank(' EPOC ', 'term'), ' EPOC ');
  });

  test('rejects empty and whitespace-only text, naming it', () {
    for (final value in ['', '   ', '\n\t']) {
      expect(
        () => checkNotBlank(value, 'term'),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'term'),
        ),
        reason: '"$value"',
      );
    }
  });
}
