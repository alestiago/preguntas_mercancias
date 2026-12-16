import 'package:dart_kit/dart_kit.dart';

/// One value of the local copy, such as the purchases: loaded once, then
/// watched and changed in memory. Saving a change is the caller's job.
///
/// A value that can't be loaded starts from a fallback, so a broken copy
/// never stops the app: the error goes to `onLoadError`.
final class LocalValue<T> {
  LocalValue({
    required Future<T> Function() load,
    required T fallback,
    required void Function(Object error, StackTrace stackTrace) onLoadError,
  }) : _loaded = _load(load, fallback, onLoadError);

  final Future<WatchedValue<T>> _loaded;

  /// The value now, once loaded.
  Future<T> read() async => (await _loaded).value;

  /// The value, then each change, once loaded.
  Stream<T> watch() =>
      Stream.fromFuture(_loaded).asyncExpand((watched) => watched.watch());

  /// Changes the value and tells the watchers. It isn't saved.
  Future<void> write(T value) async => (await _loaded).value = value;

  /// Tells the watchers the same value again, for answers that depend on the
  /// time.
  Future<void> notify() async => (await _loaded).notify();

  /// Ends every watch.
  Future<void> close() async => (await _loaded).close();

  static Future<WatchedValue<T>> _load<T>(
    Future<T> Function() load,
    T fallback,
    void Function(Object error, StackTrace stackTrace) onLoadError,
  ) async {
    try {
      return WatchedValue(await load());
    } on Object catch (error, stackTrace) {
      onLoadError(error, stackTrace);
      return WatchedValue(fallback);
    }
  }
}
