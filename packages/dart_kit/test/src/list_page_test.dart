import 'package:dart_kit/dart_kit.dart';
import 'package:test/test.dart';

void main() {
  group(ListPage, () {
    test('fromPrefix keeps the first limit items and tells more follow', () {
      final page = ListPage.fromPrefix([1, 2, 3], limit: 2);

      expect(page.items, [1, 2]);
      expect(page.hasMore, isTrue);
    });

    test('fromPrefix with no extra item has no more', () {
      final page = ListPage.fromPrefix([1, 2], limit: 2);

      expect(page.items, [1, 2]);
      expect(page.hasMore, isFalse);
    });

    test('items cannot be changed', () {
      final page = ListPage(items: [1], hasMore: false);

      expect(() => page.items.add(2), throwsUnsupportedError);
    });

    test('pages with the same items are equal', () {
      expect(
        ListPage(items: [1, 2], hasMore: true),
        ListPage(items: [1, 2], hasMore: true),
      );
    });
  });
}
