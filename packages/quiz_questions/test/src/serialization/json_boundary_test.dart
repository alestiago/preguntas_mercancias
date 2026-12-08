import 'package:json_schema_builder/json_schema_builder.dart';
import 'package:quiz_questions/src/serialization/json_boundary.dart';
import 'package:test/test.dart';

void main() {
  group('throwIfInvalid', () {
    final schema = S.object(
      required: ['id', 'count'],
      properties: {'id': S.string(), 'count': S.integer()},
    );

    test('accepts valid JSON', () async {
      await expectLater(
        throwIfInvalid(schema, {'id': 'a', 'count': 1}),
        completes,
      );
    });

    test('lists every error in one FormatException', () async {
      await expectLater(
        throwIfInvalid(schema, {'id': 1}),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message.split('\n'),
            'lines',
            hasLength(greaterThan(1)),
          ),
        ),
      );
    });
  });

  group('withFormatExceptions', () {
    test('returns what it builds', () {
      expect(withFormatExceptions(() => 42), 42);
    });

    test('turns an ArgumentError into a FormatException, naming it', () {
      expect(
        () => withFormatExceptions<void>(
          () => throw ArgumentError.value(' ', 'term', 'Must not be blank.'),
        ),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            allOf(contains('Must not be blank.'), contains('term')),
          ),
        ),
      );
    });

    test('lets other errors through', () {
      expect(
        () => withFormatExceptions<void>(() => throw StateError('broken')),
        throwsStateError,
      );
    });
  });
}
