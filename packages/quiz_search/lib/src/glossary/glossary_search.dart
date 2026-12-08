import 'package:quiz_questions/quiz_questions.dart';

import 'glossary_search_hit.dart';
import 'glossary_search_query.dart';
import '../core/search_index.dart';

/// Finds the terms of one bank's glossary by their name, their aliases or
/// their definition (ADR 0010).
///
/// It follows the rules of every [SearchIndex]. A match in the name or an
/// alias ranks above one in the definition. The glossary page lists every
/// term when the query is empty, from the [Glossary] itself.
abstract interface class GlossarySearch
    implements SearchIndex<Glossary, GlossarySearchQuery, GlossarySearchHit> {}
