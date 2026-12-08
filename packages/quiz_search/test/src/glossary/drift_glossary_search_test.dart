import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:quiz_search/src/database/search_database.dart';

final _glossary = Glossary([
  GlossaryTerm(
    id: 'epoc',
    term: 'EPOC',
    aliases: ['enfermedad pulmonar obstructiva crónica'],
    definition:
        'Enfermedad del pulmón que obstruye el flujo de aire. Su principal '
        'factor de riesgo es el tabaco.',
  ),
  GlossaryTerm(
    id: 'upp',
    term: 'Úlcera por presión',
    aliases: ['úlceras por presión', 'UPP'],
    definition: 'Lesión de la piel por una presión mantenida.',
  ),
  GlossaryTerm(
    id: 'tabaquismo',
    term: 'Tabaquismo',
    definition: 'Adicción al tabaco.',
  ),
]);

void main() {
  late SearchDatabase database;
  late DriftGlossarySearch search;

  setUp(() async {
    database = SearchDatabase(NativeDatabase.memory());
    search = DriftGlossarySearch(database, bankId: 'bank');
    await search.ensureIndexed(_glossary);
  });
  tearDown(() => search.close());

  Future<List<String>> idsFor(String text) async {
    final results = await search.search(GlossarySearchQuery(text: text));
    return [for (final hit in results.hits) hit.termId];
  }

  test('finds a term by its name, ignoring case and accents', () async {
    expect(await idsFor('ulcera'), ['upp']);
    expect(await idsFor('epoc'), ['epoc']);
  });

  test('finds a term by an alias, and says which one matched', () async {
    final results = await search.search(
      GlossarySearchQuery(text: 'pulmonar obstructiva'),
    );

    final hit = results.hits.single;
    expect(hit.termId, 'epoc');
    expect(hit.alias?.text, 'enfermedad pulmonar obstructiva crónica');
    expect(hit.alias?.ranges, isNotEmpty);
  });

  test('picks the alias that matched among several', () async {
    final results = await search.search(GlossarySearchQuery(text: 'UPP'));

    expect(results.hits.single.alias?.text, 'UPP');
  });

  test('matches the start of words', () async {
    expect(await idsFor('ulc pres'), ['upp']);
  });

  test('ranks a match in the term above one in the definition', () async {
    expect(await idsFor('tabaco'), ['tabaquismo', 'epoc']);
  });

  test('marks the matches in the term and the definition', () async {
    final results = await search.search(GlossarySearchQuery(text: 'tabaco'));

    final epoc = results.hits.last;
    expect(epoc.term.text, 'EPOC');
    expect(epoc.term.ranges, isEmpty);
    expect(epoc.alias, isNull);
    final definition = epoc.definition;
    expect(
      [
        for (final range in definition.ranges)
          definition.text.substring(range.start, range.end),
      ],
      ['tabaco'],
    );
  });

  test('an empty query, or only single letters, matches nothing', () async {
    expect(await idsFor(''), isEmpty);
    expect(await idsFor('  '), isEmpty);
    expect(await idsFor('a'), isEmpty);
  });

  test('treats operators as plain text', () async {
    expect(await idsFor('"EPOC" OR -tabaco*'), isEmpty);
    expect(await idsFor('EPOC:'), ['epoc']);
  });

  test('pages through the hits', () async {
    final first = await search.search(
      GlossarySearchQuery(text: 'tabaco', limit: 1),
    );
    final second = await search.search(
      GlossarySearchQuery(text: 'tabaco', limit: 1).nextPage(),
    );

    expect(first.hits.single.termId, 'tabaquismo');
    expect(first.hasMore, isTrue);
    expect(second.hits.single.termId, 'epoc');
    expect(second.hasMore, isFalse);
  });

  test('only finds the terms of its bank', () async {
    final other = DriftGlossarySearch(
      database,
      bankId: 'other',
      closesDatabase: false,
    );
    await other.ensureIndexed(
      Glossary([GlossaryTerm(id: 'vih', term: 'VIH', definition: 'Virus.')]),
    );

    expect(await idsFor('vih'), isEmpty);
    final results = await other.search(GlossarySearchQuery(text: 'epoc'));
    expect(results.hits, isEmpty);
  });

  test('waits for an indexing in progress', () async {
    final updated = Glossary([
      ..._glossary.terms,
      GlossaryTerm(id: 'vih', term: 'VIH', definition: 'Virus.'),
    ]);

    unawaited(search.ensureIndexed(updated));

    expect(await idsFor('vih'), ['vih']);
  });
}
