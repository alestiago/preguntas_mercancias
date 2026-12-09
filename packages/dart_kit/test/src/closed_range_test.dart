import 'package:dart_kit/dart_kit.dart';
import 'package:test/test.dart';

void main() {
  group(ClosedRange, () {
    const range = ClosedRange(1, 3);

    test('contains both bounds and what lies between', () {
      expect([0, 1, 2, 3, 4].where(range.contains), [1, 2, 3]);
    });

    test('clamps a value outside to the nearest bound', () {
      expect([0, 2, 4].map(range.clamp), [1, 2, 3]);
    });

    test('keeps doubles as doubles', () {
      const points = ClosedRange<double>(-3, 0);

      expect(points.clamp(-3.25), -3.0);
      expect(points.clamp(-0.25), -0.25);
      expect(points.contains(0.5), isFalse);
    });

    test('may be a single number', () {
      const single = ClosedRange(2, 2);

      expect(single.contains(2), isTrue);
      expect(single.clamp(5), 2);
    });

    test('rejects a min above the max', () {
      expect(() => ClosedRange(3, 1), throwsA(isA<AssertionError>()));
    });

    test('equals another range with the same bounds', () {
      expect(range, const ClosedRange(1, 3));
      expect(range, isNot(const ClosedRange(1, 4)));
      expect('$range', '[1, 3]');
    });
  });
}
