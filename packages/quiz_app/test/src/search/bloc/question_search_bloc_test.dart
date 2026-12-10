import 'dart:async';

import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/src/search/bloc/question_search_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  final catalog = QuestionCatalog([
    for (var index = 1; index <= 5; index++)
      Question(
        code: '1A0100$index',
        section: index.isOdd ? '1A' : '1B',
        prompt: 'Pregunta $index sobre el Código de Comercio',
        answers: const [
          QuestionAnswer(option: QuestionOption.a, text: 'Respuesta A'),
          QuestionAnswer(option: QuestionOption.b, text: 'Respuesta B'),
          QuestionAnswer(option: QuestionOption.c, text: 'Respuesta C'),
          QuestionAnswer(option: QuestionOption.d, text: 'Respuesta D'),
        ],
        correctOption: QuestionOption.a,
        reference: index == 1 ? 'Ley 16/1987, art. 6' : null,
      ),
  ]);

  late FakeQuestionSearch search;

  setUp(() => search = FakeQuestionSearch.closedAfterTest());

  QuestionSearchBloc buildBloc({int pageSize = 30, Duration? typingPause}) {
    final bloc = QuestionSearchBloc(
      searchRepository: testSearchRepository(questions: search),
      catalog: catalog,
      typingPause: typingPause ?? Duration.zero,
      pageSize: pageSize,
    );
    addTearDown(bloc.close);
    return bloc;
  }

  Future<QuestionSearchReady> readyState(
    QuestionSearchBloc bloc, {
    QuestionSearchStatus status = QuestionSearchStatus.done,
  }) async {
    await waitUntil(
      () => switch (bloc.state) {
        QuestionSearchReady(status: final current) => current == status,
        _ => false,
      },
    );
    return bloc.state as QuestionSearchReady;
  }

  List<String> codesOf(QuestionSearchReady state) => [
    for (final match in state.matches) match.question.code,
  ];

  test('prepares the index, then waits for text', () async {
    final bloc = buildBloc();

    expect(bloc.state, const QuestionSearchPreparing());
    final state = await readyState(bloc, status: QuestionSearchStatus.idle);

    expect(search.ensureIndexedCallCount, 1);
    expect(state.matches, isEmpty);
    expect(search.queries, isEmpty);
  });

  test('shows the matches with their questions and marks', () async {
    final bloc = buildBloc()..add(const QuestionSearchTextChanged('16/1987'));

    final state = await readyState(bloc);

    expect(state.text, '16/1987');
    final match = state.matches.single;
    expect(match.question, catalog.byCode['1A01001']);
    expect(match.reference?.text, 'Ley 16/1987, art. 6');
    expect(match.prompt.text, 'Pregunta 1 sobre el Código de Comercio');
  });

  test('keeps text typed while the index is being prepared', () async {
    final indexing = Completer<void>();
    final slowSearch = _SlowIndexingSearch(indexing.future);
    addTearDown(slowSearch.close);
    final bloc = QuestionSearchBloc(
      searchRepository: testSearchRepository(questions: slowSearch),
      catalog: catalog,
      typingPause: Duration.zero,
    );
    addTearDown(bloc.close);

    bloc.add(const QuestionSearchTextChanged('comercio'));
    await pumpEventQueue();
    expect(bloc.state, const QuestionSearchPreparing());
    indexing.complete();

    expect(codesOf(await readyState(bloc)), hasLength(5));
  });

  test('searches once after typing pauses', () async {
    final bloc = buildBloc(typingPause: const Duration(milliseconds: 50));
    await readyState(bloc, status: QuestionSearchStatus.idle);

    for (final text in ['c', 'co', 'cod', 'codi', 'codigo']) {
      bloc.add(QuestionSearchTextChanged(text));
    }
    final state = await readyState(bloc);

    expect(search.queries.map((query) => query.text), ['codigo']);
    expect(state.matches, hasLength(5));
  });

  test('treats empty or one-character text as nothing to search', () async {
    final bloc = buildBloc()..add(const QuestionSearchTextChanged('comercio'));
    await readyState(bloc);

    bloc.add(const QuestionSearchTextChanged('c'));
    final state = await readyState(bloc, status: QuestionSearchStatus.idle);

    expect(state.matches, isEmpty);
    expect(search.queries, hasLength(1));
  });

  test('searches the chosen section only, at once', () async {
    final bloc = buildBloc(typingPause: const Duration(hours: 1))
      ..add(const QuestionSearchSectionChanged('1B'));
    await readyState(bloc, status: QuestionSearchStatus.idle);

    bloc.add(const QuestionSearchTextChanged('comercio'));
    await pumpEventQueue();
    // Still waiting for typing to pause; a section change doesn't wait.
    bloc.add(const QuestionSearchSectionChanged('1A'));
    final state = await readyState(bloc);

    expect(state.section, '1A');
    expect(search.queries.single.sections, {'1A'});
    expect(codesOf(state), ['1A01001', '1A01003', '1A01005']);
  });

  test('loads more matches after the shown ones', () async {
    final bloc = buildBloc(pageSize: 2)
      ..add(const QuestionSearchTextChanged('comercio'));
    final first = await readyState(bloc);
    expect(codesOf(first), ['1A01001', '1A01002']);
    expect(first.hasMore, isTrue);

    bloc.add(const QuestionSearchMoreRequested());
    await waitUntil(
      () => codesOf(bloc.state as QuestionSearchReady).length > 2,
    );
    bloc.add(const QuestionSearchMoreRequested());
    await waitUntil(
      () => codesOf(bloc.state as QuestionSearchReady).length > 4,
    );

    final state = bloc.state as QuestionSearchReady;
    expect(codesOf(state), [
      '1A01001',
      '1A01002',
      '1A01003',
      '1A01004',
      '1A01005',
    ]);
    expect(state.hasMore, isFalse);
    expect(search.queries.map((query) => query.offset), [0, 2, 4]);
  });

  test('shows a failed search and repeats it on retry', () async {
    search.searchError = StateError('Search failed.');
    final bloc = buildBloc()..add(const QuestionSearchTextChanged('comercio'));
    await readyState(bloc, status: QuestionSearchStatus.failure);

    search.searchError = null;
    bloc.add(const QuestionSearchRetried());

    expect(codesOf(await readyState(bloc)), hasLength(5));
  });

  test('shows a failed preparation and prepares again on retry', () async {
    search.indexError = StateError('Index failed.');
    final bloc = buildBloc();
    await waitUntil(() => bloc.state is QuestionSearchPreparationFailure);

    search.indexError = null;
    bloc.add(const QuestionSearchRetried());

    await readyState(bloc, status: QuestionSearchStatus.idle);
    expect(search.ensureIndexedCallCount, 2);
  });

  test('drops the results of a search that a newer one replaced', () async {
    final slowSearch = _ControlledSearch(catalog);
    addTearDown(slowSearch.close);
    final bloc = QuestionSearchBloc(
      searchRepository: testSearchRepository(questions: slowSearch),
      catalog: catalog,
      typingPause: Duration.zero,
    );
    addTearDown(bloc.close);
    await readyState(bloc, status: QuestionSearchStatus.idle);

    bloc.add(const QuestionSearchTextChanged('primera'));
    await waitUntil(() => slowSearch.pending.length == 1);
    bloc.add(const QuestionSearchTextChanged('segunda'));
    await waitUntil(() => slowSearch.pending.length == 2);
    slowSearch.complete('segunda', ['1A01002']);
    slowSearch.complete('primera', ['1A01001']);
    await pumpEventQueue();

    final state = bloc.state as QuestionSearchReady;
    expect(state.text, 'segunda');
    expect(codesOf(state), ['1A01002']);
  });
}

final class _SlowIndexingSearch extends FakeQuestionSearch {
  _SlowIndexingSearch(this._indexing);

  final Future<void> _indexing;

  @override
  Future<void> ensureIndexed(QuestionCatalog catalog) async {
    await _indexing;
    await super.ensureIndexed(catalog);
  }
}

/// A search whose results arrive when the test says so.
final class _ControlledSearch extends FakeQuestionSearch {
  _ControlledSearch(this.catalog);

  final QuestionCatalog catalog;
  final pending = <String, Completer<QuestionSearchResults>>{};

  @override
  Future<QuestionSearchResults> search(QuestionSearchQuery query) {
    queries.add(query);
    return (pending[query.text] = Completer()).future;
  }

  void complete(String text, List<String> codes) {
    pending[text]!.complete(
      QuestionSearchResults(
        hits: [
          for (final code in codes)
            QuestionSearchHit(
              questionCode: code,
              prompt: SegmentedText.plain(catalog.byCode[code]!.prompt),
            ),
        ],
        hasMore: false,
      ),
    );
  }
}
