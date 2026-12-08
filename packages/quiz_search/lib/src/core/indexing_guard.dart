import 'search_index.dart';

/// Runs one indexing at a time for a [SearchIndex]'s `ensureIndexed`.
///
/// - A call with the source being indexed shares that indexing.
/// - A failed indexing is forgotten, so the next call starts again. The caller
///   that started it still gets the error.
/// - [running] is what `search` waits for.
final class IndexingGuard<Source> {
  Source? _source;
  Future<void>? _running;

  /// The indexing in progress or last finished, if any.
  Future<void>? get running => _running;

  /// Indexes [source] with [index], unless it is already being indexed.
  Future<void> ensure(Source source, Future<void> Function(Source) index) {
    final current = _running;
    if (current != null && identical(source, _source)) {
      return current;
    }

    final indexing = Future<void>.sync(() => index(source));
    _source = source;
    _running = indexing;
    indexing.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(_running, indexing)) {
          _running = null;
          _source = null;
        }
      },
    );
    return indexing;
  }
}
