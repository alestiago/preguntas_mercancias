import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/src/glossary/bloc/glossary_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  final glossary = Glossary([
    GlossaryTerm(
      id: 'epoc',
      term: 'EPOC',
      aliases: ['enfermedad pulmonar obstructiva crónica'],
      definition: 'Enfermedad del pulmón. Su factor de riesgo es el tabaco.',
    ),
    for (var index = 1; index <= 4; index++)
      GlossaryTerm(
        id: 'escala_$index',
        term: 'Escala $index',
        definition: 'Una escala de valoración.',
      ),
  ]);

  late FakeGlossarySearch search;

  setUp(() => search = FakeGlossarySearch.closedAfterTest());

  GlossaryBloc buildBloc({int pageSize = 30}) {
    final bloc = GlossaryBloc(
      searchRepository: testSearchRepository(glossary: search),
      glossary: glossary,
      typingPause: Duration.zero,
      pageSize: pageSize,
    );
    addTearDown(bloc.close);
    return bloc;
  }

  Future<GlossaryState> stateWith(
    GlossaryBloc bloc,
    GlossaryStatus status,
  ) async {
    await waitUntil(() => bloc.state.status == status);
    return bloc.state;
  }

  List<String> idsOf(GlossaryState state) => [
    for (final match in state.matches) match.term.id,
  ];

  test('starts idle, listing every term, without searching', () {
    final bloc = buildBloc();

    expect(bloc.state, GlossaryState());
    expect(search.queries, isEmpty);
  });

  test(
    'indexes the glossary, then shows the matches with their terms',
    () async {
      final bloc = buildBloc()..add(const GlossaryTextChanged('tabaco'));

      final state = await stateWith(bloc, GlossaryStatus.done);

      expect(search.ensureIndexedCallCount, 1);
      final match = state.matches.single;
      expect(match.term, glossary.termOf('epoc'));
      expect(match.name.text, 'EPOC');
      expect(match.definition.ranges, isNotEmpty);
      expect(match.alias, isNull);
    },
  );

  test('says which alias matched', () async {
    final bloc = buildBloc()..add(const GlossaryTextChanged('pulmonar'));

    final state = await stateWith(bloc, GlossaryStatus.done);

    expect(
      state.matches.single.alias?.text,
      'enfermedad pulmonar obstructiva crónica',
    );
  });

  test(
    'goes back to every term when the text is cleared or too short',
    () async {
      final bloc = buildBloc()..add(const GlossaryTextChanged('escala'));
      await stateWith(bloc, GlossaryStatus.done);

      bloc.add(const GlossaryTextChanged('e'));
      final state = await stateWith(bloc, GlossaryStatus.idle);

      expect(state.text, 'e');
      expect(state.matches, isEmpty);
      expect(search.queries, hasLength(1));
    },
  );

  test('loads the next page after the first', () async {
    final bloc = buildBloc(pageSize: 3)
      ..add(const GlossaryTextChanged('escala'));
    final first = await stateWith(bloc, GlossaryStatus.done);
    expect(idsOf(first), ['escala_1', 'escala_2', 'escala_3']);
    expect(first.hasMore, isTrue);

    bloc.add(const GlossaryMoreRequested());
    await waitUntil(() => bloc.state.matches.length == 4);

    expect(idsOf(bloc.state), ['escala_1', 'escala_2', 'escala_3', 'escala_4']);
    expect(bloc.state.hasMore, isFalse);
    expect(search.queries.last.offset, 3);
  });

  test('shows a failure, and searches again on retry', () async {
    search.searchError = StateError('Index broken.');
    final bloc = buildBloc()..add(const GlossaryTextChanged('epoc'));
    await stateWith(bloc, GlossaryStatus.failure);

    search.searchError = null;
    bloc.add(const GlossaryRetried());
    final state = await stateWith(bloc, GlossaryStatus.done);

    expect(idsOf(state), ['epoc']);
  });

  test('a failed indexing is a failure too', () async {
    search.indexError = StateError('Disk full.');
    final bloc = buildBloc()..add(const GlossaryTextChanged('epoc'));

    await stateWith(bloc, GlossaryStatus.failure);

    expect(search.queries, isEmpty);
  });
}
