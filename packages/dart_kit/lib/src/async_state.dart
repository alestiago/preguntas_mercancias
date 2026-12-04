import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// A value that loads asynchronously: still loading, loaded, or failed.
///
/// Switch on it exhaustively:
///
/// ```dart
/// switch (state) {
///   AsyncLoading() => ...,
///   AsyncData(:final value) => ...,
///   AsyncFailure(:final error) => ...,
/// }
/// ```
///
/// Two states are equal only if their type arguments are too, so
/// `AsyncLoading<int>()` is not equal to `AsyncLoading<String>()`.
///
/// Use it for a state that has these three cases. An empty result is data,
/// such as an empty list. A state with more cases, or with fields shared by
/// every case, is clearer as its own sealed class.
@immutable
sealed class AsyncState<T> extends Equatable {
  const AsyncState();

  const factory AsyncState.loading() = AsyncLoading<T>;

  const factory AsyncState.data(T value) = AsyncData<T>;

  const factory AsyncState.failure(Object error) = AsyncFailure<T>;

  @override
  List<Object?> get props => const [];

  /// The loaded value, or null while loading or after a failure.
  T? get valueOrNull => switch (this) {
    AsyncData<T>(:final value) => value,
    AsyncLoading<T>() || AsyncFailure<T>() => null,
  };
}

/// The value is still loading.
final class AsyncLoading<T> extends AsyncState<T> {
  const AsyncLoading();
}

/// The value loaded.
final class AsyncData<T> extends AsyncState<T> {
  const AsyncData(this.value);

  final T value;

  @override
  List<Object?> get props => [value];
}

/// The value could not be loaded.
final class AsyncFailure<T> extends AsyncState<T> {
  const AsyncFailure(this.error);

  final Object error;

  @override
  List<Object?> get props => [error];
}
