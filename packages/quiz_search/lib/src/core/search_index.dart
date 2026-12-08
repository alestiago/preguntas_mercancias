import 'search_query.dart';
import 'search_results.dart';

/// A search over content that ships with the app, such as a bank's questions
/// or its glossary.
///
/// Every index follows the same rules:
///
/// - It is scoped to one bank, given when it is created.
/// - It is built from the bundled [Source] with [ensureIndexed], and may be
///   dropped and rebuilt at any time: it holds no user data (ADR 0004).
/// - [search] follows the rules of [SearchQuery] (case and accents ignored,
///   operators as plain text, an empty query matches nothing) and returns
///   hits best first.
/// - Whoever creates it calls [close] once.
abstract interface class SearchIndex<Source, Query extends SearchQuery, Hit> {
  /// Makes the index match [source]. Cheap when it already does.
  ///
  /// Call it after [source] loads. [search] waits for an indexing in progress.
  Future<void> ensureIndexed(Source source);

  /// The hits for [query], best first.
  Future<SearchResults<Hit>> search(Query query);

  Future<void> close();
}
