/// Wraps [load] so that its first successful result is reused.
///
/// - Calls made while a load is running share that load.
/// - Once a load succeeds, every later call returns its result.
/// - A failed load is forgotten, so the next call starts a new one.
///
/// Unlike `AsyncMemoizer` of `package:async`, a failure is not cached, so a
/// caller can retry.
Future<T> Function() cacheSuccessfulFuture<T>(Future<T> Function() load) {
  Future<T>? cachedLoad;

  return () {
    final existingLoad = cachedLoad;
    if (existingLoad != null) {
      return existingLoad;
    }

    late final Future<T> newLoad;
    newLoad = Future<T>.sync(load).then(
      (value) => value,
      onError: (Object error, StackTrace stackTrace) {
        if (identical(cachedLoad, newLoad)) {
          cachedLoad = null;
        }
        Error.throwWithStackTrace(error, stackTrace);
      },
    );
    cachedLoad = newLoad;
    return newLoad;
  };
}
