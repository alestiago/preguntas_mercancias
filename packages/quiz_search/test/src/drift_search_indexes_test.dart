import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:quiz_search/src/database/search_database.dart';

void main() {
  late SearchDatabase database;
  late DriftSearchIndexes indexes;

  setUp(() {
    database = SearchDatabase(NativeDatabase.memory());
    indexes = DriftSearchIndexes(database, bankId: 'bank');
  });

  test('closing a search leaves the shared database open', () async {
    await indexes.glossary.ensureIndexed(
      Glossary([GlossaryTerm(id: 'epoc', term: 'EPOC', definition: 'Def.')]),
    );

    await indexes.questions.close();
    final results = await indexes.glossary.search(
      GlossarySearchQuery(text: 'epoc'),
    );

    expect(results.hits.single.termId, 'epoc');
    await indexes.close();
  });

  test('both searches use the same database', () async {
    await indexes.glossary.ensureIndexed(
      Glossary([GlossaryTerm(id: 'epoc', term: 'EPOC', definition: 'Def.')]),
    );

    expect(
      await database.select(database.glossarySearchEntries).get(),
      hasLength(1),
    );
    await indexes.close();
  });

  test('closes the database once, however often it is asked', () async {
    final first = indexes.close();
    final second = indexes.close();

    expect(identical(first, second), isTrue);
    await first;
  });
}
