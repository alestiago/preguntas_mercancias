import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

/// Lets a Bloc or Cubit follow one stream at a time.
///
/// Listening again cancels the stream before, so a retry or a longer page
/// drops the old results, and closing cancels the last one.
mixin StreamWatching<State> on BlocBase<State> {
  StreamSubscription<Object?>? _subscription;

  /// Follows [stream] in place of the one before.
  ///
  /// An error is reported through [addError], then given to [onError].
  @protected
  void listenTo<T>(
    Stream<T> stream, {
    required void Function(T value) onData,
    required void Function(Object error) onError,
  }) {
    unawaited(_subscription?.cancel());
    _subscription = stream.listen(
      onData,
      onError: (Object error, StackTrace stackTrace) {
        addError(error, stackTrace);
        onError(error);
      },
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
