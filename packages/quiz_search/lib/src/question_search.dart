import 'package:quiz_questions/quiz_questions.dart';

import 'question_search_query.dart';
import 'question_search_results.dart';

/// Finds the questions of one bank by their code, prompt, answers or legal
/// reference.
///
/// An implementation is scoped to one bank, given when it is created, like the
/// stores of `quiz_persistence`. Whoever creates it calls [close] once.
abstract interface class QuestionSearch {
  /// Makes the index match [catalog]. Cheap when it already does.
  ///
  /// Call it after the catalog loads. [search] waits for an indexing in
  /// progress.
  Future<void> ensureIndexed(QuestionCatalog catalog);

  /// The questions that match [query], best first.
  ///
  /// An empty query matches nothing.
  Future<QuestionSearchResults> search(QuestionSearchQuery query);

  Future<void> close();
}
