import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/src/database/search_database.dart';
import 'package:quiz_search/src/glossary/glossary_search_index.dart';

GlossaryTerm _term(
  String id, {
  String? term,
  String definition = 'Definición.',
  List<String> aliases = const [],
}) {
  return GlossaryTerm(
    id: id,
    term: term ?? id.toUpperCase(),
    definition: definition,
    aliases: aliases,
  );
}

void main() {
  late SearchDatabase database;

  setUp(() => database = SearchDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<List<GlossarySearchEntry>> entriesOf(String bankId) {
    return (database.select(database.glossarySearchEntries)
          ..where((entry) => entry.bankId.equals(bankId))
          ..orderBy([(entry) => OrderingTerm.asc(entry.termId)]))
        .get();
  }

  test('builds one row per term, with its aliases on lines', () async {
    final rebuilt = await GlossarySearchIndex(database, bankId: 'bank')
        .ensureIndexed(
          Glossary([
            _term(
              'epoc',
              aliases: ['enfermedad pulmonar obstructiva crónica', 'BPCO'],
            ),
            _term('vih'),
          ]),
        );

    expect(rebuilt, isTrue);
    final entries = await entriesOf('bank');
    expect(entries.map((entry) => entry.termId), ['epoc', 'vih']);
    expect(entries.first.term, 'EPOC');
    expect(
      entries.first.aliases,
      'enfermedad pulmonar obstructiva crónica\nBPCO',
    );
    expect(entries.first.definition, 'Definición.');
    expect(entries.last.aliases, '');
  });

  test('does nothing when the glossary has not changed', () async {
    await GlossarySearchIndex(
      database,
      bankId: 'bank',
    ).ensureIndexed(Glossary([_term('epoc')]));

    // A new index on the same file, as on the next launch.
    final rebuilt = await GlossarySearchIndex(
      database,
      bankId: 'bank',
    ).ensureIndexed(Glossary([_term('epoc')]));

    expect(rebuilt, isFalse);
  });

  test('rebuilds when a definition or an alias changes', () async {
    final index = GlossarySearchIndex(database, bankId: 'bank');
    await index.ensureIndexed(Glossary([_term('epoc')]));

    expect(
      await index.ensureIndexed(
        Glossary([_term('epoc', definition: 'Otra definición.')]),
      ),
      isTrue,
    );
    expect(
      await index.ensureIndexed(
        Glossary([
          _term('epoc', definition: 'Otra definición.', aliases: ['BPCO']),
        ]),
      ),
      isTrue,
    );
    final entries = await entriesOf('bank');
    expect(entries.single.definition, 'Otra definición.');
    expect(entries.single.aliases, 'BPCO');
  });

  test('keeps the rows of other banks', () async {
    await GlossarySearchIndex(
      database,
      bankId: 'other',
    ).ensureIndexed(Glossary([_term('vih')]));

    await GlossarySearchIndex(
      database,
      bankId: 'bank',
    ).ensureIndexed(Glossary([_term('epoc')]));

    expect((await entriesOf('other')).single.termId, 'vih');
    expect((await entriesOf('bank')).single.termId, 'epoc');
  });

  test('empties the bank for an empty glossary', () async {
    final index = GlossarySearchIndex(database, bankId: 'bank');
    await index.ensureIndexed(Glossary([_term('epoc')]));

    await index.ensureIndexed(Glossary.empty);

    expect(await entriesOf('bank'), isEmpty);
  });

  test('the fingerprint changes exactly when the rows would', () {
    expect(
      glossarySearchFingerprint(Glossary([_term('epoc')])),
      glossarySearchFingerprint(Glossary([_term('epoc')])),
    );
    expect(
      glossarySearchFingerprint(Glossary([_term('epoc')])),
      isNot(
        glossarySearchFingerprint(
          Glossary([
            _term('epoc', aliases: ['BPCO']),
          ]),
        ),
      ),
    );
  });
}
