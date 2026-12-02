import 'package:dart_kit/dart_kit.dart';
import 'package:test/test.dart';

void main() {
  group(AsyncState, () {
    test('named constructors build each case', () {
      expect(const AsyncState<int>.loading(), isA<AsyncLoading<int>>());
      expect(const AsyncState<int>.data(1), const AsyncData<int>(1));
      expect(
        const AsyncState<int>.failure('error'),
        const AsyncFailure<int>('error'),
      );
    });

    test('compares by value', () {
      expect(const AsyncLoading<int>(), const AsyncLoading<int>());
      expect(const AsyncData(1), const AsyncData(1));
      expect(const AsyncData(1), isNot(const AsyncData(2)));
      expect(const AsyncFailure<int>('a'), const AsyncFailure<int>('a'));
      expect(const AsyncFailure<int>('a'), isNot(const AsyncFailure<int>('b')));
    });

    test('states of different types are not equal', () {
      expect(const AsyncLoading<int>(), isNot(const AsyncLoading<String>()));
      expect(
        const AsyncFailure<int>('a'),
        isNot(const AsyncFailure<String>('a')),
      );
    });

    test('valueOrNull is the value only once loaded', () {
      expect(const AsyncLoading<int>().valueOrNull, isNull);
      expect(const AsyncData(1).valueOrNull, 1);
      expect(const AsyncFailure<int>('error').valueOrNull, isNull);
    });
  });
}
