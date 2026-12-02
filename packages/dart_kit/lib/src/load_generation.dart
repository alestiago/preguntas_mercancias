/// Tells a finished asynchronous load whether a newer one replaced it.
///
/// Cancelling a load can't undo I/O that already started, so its result
/// arrives anyway. Take a generation when a load starts and drop the result if
/// that generation is no longer current:
///
/// ```dart
/// final generation = loads.start();
/// final result = await load();
/// if (!loads.isCurrent(generation)) return;
/// ```
final class LoadGeneration {
  int _current = 0;

  /// The generation of the most recent load.
  int get current => _current;

  /// Starts a load and returns its generation. Every earlier load is stale.
  int start() => ++_current;

  /// Makes every load started so far stale, for example on close.
  void invalidate() => _current += 1;

  /// Whether [generation] belongs to the most recent load.
  bool isCurrent(int generation) => generation == _current;
}
