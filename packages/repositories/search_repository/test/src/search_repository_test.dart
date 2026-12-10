import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:search_repository/search_repository.dart';

void main() {
  late List<String> calls;
  late SearchRepository repository;
  final catalog = QuestionCatalog(const []);

  setUp(() {
    calls = [];
    repository = SearchRepository(
      questions: _QuestionSearch(calls),
      glossary: _GlossarySearch(calls),
    );
  });

  test('indexes the questions before searching them', () async {
    await repository.searchQuestions(
      catalog,
      QuestionSearchQuery(text: 'freno'),
    );

    expect(calls, ['index questions', 'search questions']);
  });

  test('indexes the questions before finding every match', () async {
    expect(
      await repository.findAllQuestionCodes(
        catalog,
        QuestionSearchQuery(text: 'freno'),
      ),
      ['1A01001'],
    );
    expect(calls, ['index questions', 'find question codes']);
  });

  test('indexes the glossary before searching it', () async {
    await repository.searchGlossary(
      Glossary.empty,
      GlossarySearchQuery(text: 'carta'),
    );

    expect(calls, ['index glossary', 'search glossary']);
  });

  test('does not search when indexing fails', () async {
    final failing = SearchRepository(
      questions: _QuestionSearch(calls, indexError: StateError('No index.')),
      glossary: _GlossarySearch(calls),
    );

    await expectLater(
      failing.searchQuestions(catalog, QuestionSearchQuery(text: 'freno')),
      throwsStateError,
    );
    expect(calls, ['index questions']);
  });

  test('closes both indexes', () async {
    await repository.close();

    expect(calls, containsAll(['close questions', 'close glossary']));
  });
}

final class _QuestionSearch implements QuestionSearch {
  _QuestionSearch(this.calls, {this.indexError});

  final List<String> calls;
  final Object? indexError;

  @override
  Future<void> ensureIndexed(QuestionCatalog catalog) async {
    calls.add('index questions');
    if (indexError case final error?) throw error;
  }

  @override
  Future<QuestionSearchResults> search(QuestionSearchQuery query) async {
    calls.add('search questions');
    return const SearchResults.empty();
  }

  @override
  Future<List<String>> findAllCodes(QuestionSearchQuery query) async {
    calls.add('find question codes');
    return ['1A01001'];
  }

  @override
  Future<void> close() async => calls.add('close questions');
}

final class _GlossarySearch implements GlossarySearch {
  _GlossarySearch(this.calls);

  final List<String> calls;

  @override
  Future<void> ensureIndexed(Glossary glossary) async =>
      calls.add('index glossary');

  @override
  Future<SearchResults<GlossarySearchHit>> search(
    GlossarySearchQuery query,
  ) async {
    calls.add('search glossary');
    return const SearchResults.empty();
  }

  @override
  Future<void> close() async => calls.add('close glossary');
}
