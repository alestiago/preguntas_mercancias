import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

/// Finds the questions and glossary terms of one bank (ADR 0010, ADR 0011).
///
/// Its data clients are the two indexes of `quiz_search`, which it owns and
/// closes. Its rule: a search first makes its index match the content, which
/// is cheap once it does, so callers never search a stale index. Indexing
/// the bank as soon as it loads is a BLoC's job (`HomeBloc`), since the bank
/// is another repository's.
final class SearchRepository {
  SearchRepository({required this._questions, required this._glossary});

  final QuestionSearch _questions;
  final GlossarySearch _glossary;

  /// Makes the question index match [catalog]. Cheap when it already does;
  /// a failed indexing is forgotten, so the next call tries again.
  Future<void> indexQuestions(QuestionCatalog catalog) =>
      _questions.ensureIndexed(catalog);

  /// The questions of [catalog] that match [query], best first. An empty
  /// query matches nothing.
  Future<QuestionSearchResults> searchQuestions(
    QuestionCatalog catalog,
    QuestionSearchQuery query,
  ) async {
    await indexQuestions(catalog);
    return _questions.search(query);
  }

  /// The codes of every question of [catalog] that matches [query], best
  /// first, without pages or highlights, such as to draw a simulacro from
  /// them.
  Future<List<String>> findAllQuestionCodes(
    QuestionCatalog catalog,
    QuestionSearchQuery query,
  ) async {
    await indexQuestions(catalog);
    return _questions.findAllCodes(query);
  }

  /// Makes the glossary index match [glossary]. Cheap when it already does.
  Future<void> indexGlossary(Glossary glossary) =>
      _glossary.ensureIndexed(glossary);

  /// The terms of [glossary] that match [query]: a match in the name or an
  /// alias above one in the definition.
  Future<SearchResults<GlossarySearchHit>> searchGlossary(
    Glossary glossary,
    GlossarySearchQuery query,
  ) async {
    await indexGlossary(glossary);
    return _glossary.search(query);
  }

  /// Closes both indexes. The database they share closes after them, by
  /// whoever opened it.
  Future<void> close() async {
    await Future.wait<void>([_questions.close(), _glossary.close()]);
  }
}
