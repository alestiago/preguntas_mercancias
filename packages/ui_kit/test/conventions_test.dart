import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Widgets that set up the design system instead of drawing something.
const _providers = {'UiKitApp', 'UiKitTheme'};

/// Widgets whose content is a string because they annotate ranges of it, which
/// widget slots cannot express (ADR 0006). They may take `text`.
const _rangeOfTextComponents = {'AppAnnotatedText'};

/// Checks the rules of ADR 0006 that a reader can verify from the source.
void main() {
  final sources = Directory('lib/src')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .where((file) => !file.path.startsWith('lib/src/internal/'))
      .toList();
  final widgetPattern = RegExp(
    r'^(?:(?:final|base) )?class ([A-Z]\w*) extends State(?:less|ful)Widget',
    multiLine: true,
  );

  for (final file in sources) {
    final source = file.readAsStringSync();
    final widgets = [
      for (final match in widgetPattern.allMatches(source))
        if (!_providers.contains(match.group(1))) match.group(1)!,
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

    test('${file.path} does not expose Material', () {
      // Unprefixed or re-exported, a Material type could be in any signature.
      final imports = RegExp(
        "^(?:import|export) 'package:flutter/(?:material|cupertino).*",
        multiLine: true,
      ).allMatches(source).map((match) => match.group(0)!);
      expect(imports, everyElement(endsWith(' as material;')));

      // Prefixed, only bodies may use it. Formatted code has declarations at
      // indentation 0, members at 2 and their wrapped parameters at 4.
      final declaration = RegExp(r'^(?!import)\S.*\bmaterial\.');
      final member = RegExp(r'^  [^\s/](?:(?!=>| = ).)*\bmaterial\.');
      final parameter = RegExp(
        r'^    (?:required )?material\.[\w.<>?]+ \w+(?:,| = )',
      );
      final exposed = source
          .split('\n')
          .where(
            (line) =>
                declaration.hasMatch(line) ||
                member.hasMatch(line) ||
                parameter.hasMatch(line),
          );
      expect(exposed, isEmpty);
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
        final fields = RegExp(r'final (?:String|IconData|TextSpan)\?? (\w+);')
            .allMatches(body);

        final allowed = {
          'semanticLabel',
          if (_rangeOfTextComponents.contains(widget)) 'text',
        };
        expect([
          for (final field in fields)
            if (!allowed.contains(field.group(1))) field.group(1),
        ], isEmpty);
      });
    }
  }
}
