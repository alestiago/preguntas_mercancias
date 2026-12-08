/// Search over the content that ships with the apps: the contracts the app
/// depends on (`SearchIndex`, `QuestionSearch`, `GlossarySearch`), their
/// results, and their implementations over SQLite FTS5 indexes, which
/// `DriftSearchIndexes` opens together.
library;

export 'src/core/search_index.dart';
export 'src/core/search_query.dart';
export 'src/core/search_results.dart';
export 'src/drift_search_indexes.dart';
export 'src/glossary/drift_glossary_search.dart';
export 'src/glossary/glossary_search.dart';
export 'src/glossary/glossary_search_hit.dart';
export 'src/glossary/glossary_search_query.dart';
export 'src/question/drift_question_search.dart';
export 'src/question/question_search.dart';
export 'src/question/question_search_query.dart';
export 'src/question/question_search_results.dart';
