import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

import '../src/support/directory_tree.dart';

void main() {
  WidgetbookComponent component(String name) => WidgetbookComponent(
    name: name,
    useCases: [
      WidgetbookUseCase(name: 'Default', builder: (_) => const SizedBox()),
    ],
  );

  /// Each folder and component as its path, depth first.
  List<String> paths(List<WidgetbookNode> nodes, [String parent = '']) => [
    for (final node in nodes) ...[
      '$parent${node.name}',
      if (node is! WidgetbookComponent)
        ...paths(node.children ?? const [], '$parent${node.name}/'),
    ],
  ];

  test('nests folders under a category per first segment, in order', () {
    final tree = directoryTree({
      'ui_kit/lib/src/pill': [component('AppPill')],
      'quiz_app/lib/src/home': [component('Home')],
      'ui_kit/lib/src/stat': [component('AppStat')],
    });

    expect(tree.map((node) => node.runtimeType), [
      WidgetbookCategory,
      WidgetbookCategory,
    ]);
    expect(paths(tree), [
      'ui_kit',
      'ui_kit/lib',
      'ui_kit/lib/src',
      'ui_kit/lib/src/pill',
      'ui_kit/lib/src/pill/AppPill',
      'ui_kit/lib/src/stat',
      'ui_kit/lib/src/stat/AppStat',
      'quiz_app',
      'quiz_app/lib',
      'quiz_app/lib/src',
      'quiz_app/lib/src/home',
      'quiz_app/lib/src/home/Home',
    ]);
  });
}
