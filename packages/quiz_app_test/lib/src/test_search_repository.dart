import 'package:quiz_search/quiz_search.dart';
import 'package:search_repository/search_repository.dart';

import 'fakes/fake_glossary_search.dart';
import 'fakes/fake_question_search.dart';

/// The real [SearchRepository] over [questions] and [glossary], fake indexes
/// closed after the test unless given: it has no fake of its own (ADR 0011).
SearchRepository testSearchRepository({
  QuestionSearch? questions,
  GlossarySearch? glossary,
}) {
  return SearchRepository(
    questions: questions ?? FakeQuestionSearch.closedAfterTest(),
    glossary: glossary ?? FakeGlossarySearch.closedAfterTest(),
  );
}
