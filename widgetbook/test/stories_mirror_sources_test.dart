import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

import '../src/widgetbook_directories.dart';

/// Where the package mirrored by each folder of `src/` lives. Add a package
/// here when it gets its first story.
const _packageRoots = {
  'ui_kit': '../packages/ui_kit',
  'quiz_app': '../packages/quiz_app',
  'pm_app': '../apps/pm_app',
  'scs_preguntas': '../apps/scs_preguntas',
};

/// Widgets that set up the design system instead of drawing something.
const _providers = {'UiKitApp', 'UiKitTheme'};

const _storySuffix = '.widgetbook.dart';

void main() {
  for (final MapEntry(key: package, value: root) in _packageRoots.entries) {
    for (final story in _dartFiles('src/$package')) {
      test('$story mirrors a source file', () {
        final source = story
            .replaceFirst('src/$package', root)
            .replaceFirst(_storySuffix, '.dart');

        expect(story, endsWith(_storySuffix));
        expect(File(source).existsSync(), isTrue, reason: source);
      });
    }
  }

  final root = _packageRoots['ui_kit']!;
  for (final source in _dartFiles('$root/lib/src')) {
    final widgets = RegExp(
      r'^(?:final )?class ([A-Z]\w*) extends State(?:less|ful)Widget',
      multiLine: true,
    ).allMatches(File(source).readAsStringSync());

    for (final widget in widgets) {
      final name = widget.group(1)!;
      if (_providers.contains(name)) {
        continue;
      }

      test('$name has a registered story at the mirrored path', () {
        final path = source.replaceFirst('$root/', 'ui_kit/');
        final story = 'src/${path.replaceFirst('.dart', _storySuffix)}';
        final folder = path.substring(0, path.lastIndexOf('/'));

        expect(File(story).existsSync(), isTrue, reason: story);
        expect(_componentPaths(), contains('$folder/$name'));
      });
    }
  }
}

List<String> _dartFiles(String directory) {
  return [
    for (final entity in Directory(directory).listSync(recursive: true))
      if (entity is File && entity.path.endsWith('.dart')) entity.path,
  ]..sort();
}

List<String> _componentPaths() {
  final paths = <String>[];

  void visit(WidgetbookNode node, String parent) {
    final path = '$parent${node.name}';
    if (node is WidgetbookComponent) {
      paths.add(path);
      return;
    }
    for (final child in node.children ?? const <WidgetbookNode>[]) {
      visit(child, '$path/');
    }
  }

  for (final node in widgetbookDirectories) {
    visit(node, '');
  }
  return paths;
}
