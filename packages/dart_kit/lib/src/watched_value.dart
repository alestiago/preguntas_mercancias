import 'dart:async';

/// A value that watchers follow.
///
/// Each watcher gets the current value as soon as it listens, then every
/// value set after, until [close]. Setting a value notifies watchers even when
/// it equals the one before.
final class WatchedValue<T> {
  WatchedValue(this._value);

  T _value;
  final StreamController<T> _changes = StreamController<T>.broadcast();

  T get value => _value;

  /// Changes the value. After [close], watchers are no longer told.
  set value(T value) {
    _value = value;
    if (!_changes.isClosed) {
      _changes.add(value);
    }
  }

  /// Sends the current value to every watcher again, for watchers whose
  /// answer depends on something else that changed, such as the time.
  void notify() => value = _value;

  /// Gives [error] to every watcher. The value stays as it was.
  void addError(Object error, [StackTrace? stackTrace]) {
    if (!_changes.isClosed) {
      _changes.addError(error, stackTrace);
    }
  }

  /// The current value, then every change. It listens to the changes at once,
  /// so a value set right after the first one is not missed.
  Stream<T> watch() {
    return Stream.multi((listener) {
      listener.add(_value);
      final subscription = _changes.stream.listen(
        listener.add,
        onError: listener.addError,
        onDone: listener.close,
      );
      listener.onCancel = subscription.cancel;
    });
  }

  /// Ends every watch. A watch that starts later gets the value, then ends.
  Future<void> close() => _changes.close();
}
