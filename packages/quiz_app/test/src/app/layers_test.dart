import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The layer rules of ADR 0011 that a reviewer would otherwise check by hand.
void main() {
  final sources = [
    for (final entity in Directory('lib/src').listSync(recursive: true))
      if (entity is File && entity.path.endsWith('.dart')) entity,
  ];
  // The composition root opens the data clients and builds the repositories.
  bool isCompositionRoot(File file) =>
      file.path.replaceAll(r'\', '/').contains('lib/src/app/');

  test('only the composition root imports a data client', () {
    final offenders = [
      for (final file in sources)
        if (!isCompositionRoot(file) &&
            RegExp(
              r"^import 'package:(quiz_database|quiz_search)/",
              multiLine: true,
            ).hasMatch(file.readAsStringSync()))
          file.path,
    ];

    expect(
      offenders,
      isEmpty,
      reason: 'Features reach data through repositories (ADR 0011).',
    );
  });

  test('screens never call a repository themselves', () {
    // A repository read from the context may only be handed to a BLoC.
    final direct = RegExp(r'context\s*\.\s*read<\w+Repository>\(\)\s*\.');
    final offenders = [
      for (final file in sources)
        if (!isCompositionRoot(file) &&
            direct.hasMatch(file.readAsStringSync()))
          file.path,
    ];

    expect(
      offenders,
      isEmpty,
      reason:
          'A page or widget creates a BLoC with the repository and asks the '
          'BLoC (ADR 0011).',
    );
  });

  test('the checks see the sources', () {
    expect(sources, isNotEmpty);
    expect(sources.where(isCompositionRoot), isNotEmpty);
  });
}
