import 'dart:async';

import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:test/test.dart';

final _catalog = QuestionCatalog(const []);
final _glossary = Glossary([
  GlossaryTerm(id: 'cmr', term: 'CMR', definition: 'Carta de porte.'),
]);

void main() {
  late int catalogLoads;
  late int glossaryLoads;

  setUp(() {
    catalogLoads = 0;
    glossaryLoads = 0;
  });

  QuestionBankRepository repository({
    Future<QuestionCatalog> Function()? loadCatalog,
    Future<Glossary> Function()? loadGlossary,
  }) {
    final bank = QuestionBankRepository(
      loadCatalog:
          loadCatalog ??
          () async {
            catalogLoads += 1;
            return _catalog;
          },
      loadGlossary:
          loadGlossary ??
          () async {
            glossaryLoads += 1;
            return _glossary;
          },
    );
    addTearDown(bank.close);
    return bank;
  }

  group('loadCatalog', () {
    test('loads once and shares the catalog', () async {
      final bank = repository();

      final loads = await Future.wait([bank.loadCatalog(), bank.loadCatalog()]);
      await bank.loadCatalog();

      expect(loads, [_catalog, _catalog]);
      expect(catalogLoads, 1);
      expect(glossaryLoads, 1);
    });

    test('tries again after a failure', () async {
      var fails = true;
      final bank = repository(
        loadCatalog: () async {
          catalogLoads += 1;
          if (fails) throw StateError('No assets.');
          return _catalog;
        },
      );

      await expectLater(bank.loadCatalog(), throwsStateError);
      fails = false;

      expect(await bank.loadCatalog(), _catalog);
      expect(catalogLoads, 2);
    });

    test('completes once the glossary has loaded too', () async {
      final glossary = Completer<Glossary>();
      final bank = repository(loadGlossary: () => glossary.future);

      var loaded = false;
      unawaited(bank.loadCatalog().then((_) => loaded = true));
      await pumpEventQueue();
      expect(loaded, isFalse);

      glossary.complete(_glossary);
      await pumpEventQueue();
      expect(loaded, isTrue);
      expect(bank.glossary, _glossary);
    });
  });

  group('glossary', () {
    test('is empty until the catalog loads', () async {
      final bank = repository();

      expect(bank.glossary, Glossary.empty);
      await bank.loadCatalog();
      expect(bank.glossary, _glossary);
    });

    test('a glossary that fails stays empty, and the catalog loads', () async {
      final bank = repository(
        loadGlossary: () async => throw StateError('Bad glossary.'),
      );

      expect(await bank.loadCatalog(), _catalog);
      expect(bank.glossary, Glossary.empty);
    });

    test('a later catalog load tries the glossary again', () async {
      var catalogFails = true;
      var glossaryFails = true;
      final bank = repository(
        loadCatalog: () async {
          if (catalogFails) throw StateError('No assets.');
          return _catalog;
        },
        loadGlossary: () async {
          if (glossaryFails) throw StateError('Bad glossary.');
          return _glossary;
        },
      );

      await expectLater(bank.loadCatalog(), throwsStateError);
      catalogFails = false;
      glossaryFails = false;
      await bank.loadCatalog();

      expect(bank.glossary, _glossary);
    });

    test('is watched from its current value', () async {
      final bank = repository();

      final values = bank.watchGlossary().take(2).toList();
      await bank.loadCatalog();

      expect(await values, [Glossary.empty, _glossary]);
    });
  });
}
