import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/src/history/cubit/answer_history_search_cubit.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  final catalog = QuestionCatalog([
    for (final (code, prompt) in [
      ('1C04010', '¿Cuándo puede retirar del tacógrafo su tarjeta?'),
      ('1C04012', '¿Dónde va el conmutador del tacógrafo?'),
      ('1A01001', '¿Cómo cobra una empresa de transportes?'),
    ])
      Question(
        code: code,
        section: code.substring(0, 2),
        prompt: prompt,
        answers: const [
          QuestionAnswer(option: QuestionOption.a, text: 'Respuesta A'),
          QuestionAnswer(option: QuestionOption.b, text: 'Respuesta B'),
          QuestionAnswer(option: QuestionOption.c, text: 'Respuesta C'),
          QuestionAnswer(option: QuestionOption.d, text: 'Respuesta D'),
        ],
        correctOption: QuestionOption.a,
      ),
  ]);

  AnswerHistorySearchCubit buildCubit(
    QuestionSearch search, {
    Duration typingPause = Duration.zero,
  }) {
    final cubit = AnswerHistorySearchCubit(
      searchRepository: testSearchRepository(questions: search),
      catalog: catalog,
      typingPause: typingPause,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  Future<void> waitForStatus(
    AnswerHistorySearchCubit cubit,
    AnswerHistorySearchStatus status,
  ) {
    return waitUntil(() => cubit.state.status == status);
  }

  test('starts idle, showing every answer', () {
    final cubit = buildCubit(FakeQuestionSearch.closedAfterTest());

    expect(cubit.state, AnswerHistorySearchState());
    expect(cubit.state.questionCodes, isNull);
  });

  test('finds the questions the text matches, ignoring accents', () async {
    final search = FakeQuestionSearch.closedAfterTest();
    final cubit = buildCubit(search)..textChanged('tacografo');

    expect(cubit.state.status, AnswerHistorySearchStatus.searching);
    await waitForStatus(cubit, AnswerHistorySearchStatus.done);

    expect(
      cubit.state,
      AnswerHistorySearchState(
        text: 'tacografo',
        questionCodes: {'1C04010', '1C04012'},
        status: AnswerHistorySearchStatus.done,
      ),
    );
    expect(search.ensureIndexedCallCount, 1);
  });

  test('treats one character, or clearing, as nothing typed', () async {
    final search = FakeQuestionSearch.closedAfterTest();
    final cubit = buildCubit(search)..textChanged('t');

    expect(cubit.state, AnswerHistorySearchState(text: 't'));

    cubit.textChanged('empresa');
    await waitForStatus(cubit, AnswerHistorySearchStatus.done);
    cubit.textChanged('');

    expect(cubit.state, AnswerHistorySearchState());
    expect(search.queries.map((query) => query.text), ['empresa']);
  });

  test('keeps the questions found before while a new search runs', () async {
    final cubit = buildCubit(FakeQuestionSearch.closedAfterTest())
      ..textChanged('empresa');
    await waitForStatus(cubit, AnswerHistorySearchStatus.done);

    cubit.textChanged('tacógrafo');

    expect(cubit.state.status, AnswerHistorySearchStatus.searching);
    expect(cubit.state.questionCodes, {'1A01001'});
  });

  test('searches only once typing pauses', () async {
    final search = FakeQuestionSearch.closedAfterTest();
    final cubit = buildCubit(
      search,
      typingPause: const Duration(milliseconds: 20),
    );

    cubit
      ..textChanged('ta')
      ..textChanged('tac')
      ..textChanged('tacógrafo');
    await waitForStatus(cubit, AnswerHistorySearchStatus.done);

    expect(search.queries.map((query) => query.text), ['tacógrafo']);
  });

  test('drops the result of a search that a newer one replaced', () async {
    final search = _HeldQuestionSearch();
    addTearDown(search.close);
    final cubit = buildCubit(search)..textChanged('empresa');
    await waitUntil(() => search.held.length == 1);

    cubit.textChanged('tacógrafo');
    await waitUntil(() => search.held.length == 2);
    search.held[1].complete(['1C04010']);
    await waitForStatus(cubit, AnswerHistorySearchStatus.done);
    search.held[0].complete(['1A01001']);
    await pumpEventQueue();

    expect(cubit.state.text, 'tacógrafo');
    expect(cubit.state.questionCodes, {'1C04010'});
  });

  test('reports a failure, keeps the questions before and retries', () async {
    final search = FakeQuestionSearch.closedAfterTest();
    final cubit = buildCubit(search)..textChanged('empresa');
    await waitForStatus(cubit, AnswerHistorySearchStatus.done);

    search.searchError = StateError('index broken');
    cubit.textChanged('tacógrafo');
    await waitForStatus(cubit, AnswerHistorySearchStatus.failure);

    expect(cubit.state.text, 'tacógrafo');
    expect(cubit.state.questionCodes, {'1A01001'});

    search.searchError = null;
    cubit.retry();
    await waitForStatus(cubit, AnswerHistorySearchStatus.done);

    expect(cubit.state.questionCodes, {'1C04010', '1C04012'});
  });

  test('reports a failure to prepare the index', () async {
    final search = FakeQuestionSearch.closedAfterTest()
      ..indexError = StateError('no index');
    final cubit = buildCubit(search)..textChanged('empresa');

    await waitForStatus(cubit, AnswerHistorySearchStatus.failure);

    expect(cubit.state.questionCodes, isNull);
  });

  test('ignores a retry when nothing failed', () async {
    final search = FakeQuestionSearch.closedAfterTest();
    final cubit = buildCubit(search)..retry();
    await pumpEventQueue();

    expect(cubit.state, AnswerHistorySearchState());
    expect(search.queries, isEmpty);
  });
}

/// Holds each [findAllCodes] until the test completes it.
class _HeldQuestionSearch extends FakeQuestionSearch {
  final held = <Completer<List<String>>>[];

  @override
  Future<List<String>> findAllCodes(QuestionSearchQuery query) {
    final completer = Completer<List<String>>();
    held.add(completer);
    return completer.future;
  }
}
