import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the rules of ADR 0006 that a reader can verify from the source.
void main() {
  final sources = Directory('lib/src')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList();
  final widgetPattern = RegExp(
    r'^(?:(?:final|base) )?class ([A-Z]\w*) extends State(?:less|ful)Widget',
    multiLine: true,
  );

  for (final file in sources) {
    final source = file.readAsStringSync();
    final widgets = [
      for (final match in widgetPattern.allMatches(source)) match.group(1)!,
    ];

    test('${file.path} is exported', () {
      final export = file.path.replaceFirst('lib/', '');
      expect(
        File('lib/ui_kit.dart').readAsStringSync(),
        contains("export '$export'"),
      );
    });

    test('${file.path} has a test at the mirrored path', () {
      final testPath = file.path
          .replaceFirst('lib/', 'test/')
          .replaceFirst('.dart', '_test.dart');
      expect(File(testPath).existsSync(), isTrue, reason: testPath);
    });

    for (final widget in widgets) {
      test('$widget has a ${widget}Style', () {
        expect(source, contains('class ${widget}Style '));
        expect(source, contains('final ${widget}Style? style;'));
      });

      test('$widget takes widgets, not text or icons', () {
        final body = source.substring(
          source.indexOf('class $widget extends'),
          source.indexOf('class ${widget}Style '),
        );
        final fields = RegExp(
          r'final (?:String|IconData|TextSpan)\?? (\w+);',
        ).allMatches(body);

        expect([
          for (final field in fields)
            if (field.group(1) != 'semanticLabel') field.group(1),
        ], isEmpty);
      });
    }
  }
}
