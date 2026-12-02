import 'package:dart_kit/dart_kit.dart';
import 'package:test/test.dart';

void main() {
  group(LoadGeneration, () {
    test('a started load is current until another starts', () {
      final loads = LoadGeneration();

      final first = loads.start();
      expect(loads.isCurrent(first), isTrue);
      expect(loads.current, first);

      final second = loads.start();
      expect(loads.isCurrent(first), isFalse);
      expect(loads.isCurrent(second), isTrue);
    });

    test('invalidate makes every started load stale', () {
      final loads = LoadGeneration();
      final generation = loads.start();

      loads.invalidate();

      expect(loads.isCurrent(generation), isFalse);
    });
  });
}
