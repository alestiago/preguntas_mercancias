/// Finds the questions and glossary terms of one bank, over the indexes of
/// `quiz_search` (ADR 0011).
library;

export 'package:quiz_search/quiz_search.dart'
    show
        GlossarySearchHit,
        GlossarySearchQuery,
        QuestionSearchHit,
        QuestionSearchQuery,
        QuestionSearchResults,
        SearchResults;

export 'src/search_repository.dart';
