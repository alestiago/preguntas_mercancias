import 'package:equatable/equatable.dart';

/// The numbers from [min] to [max], both included, such as the points a
/// setting allows.
///
/// With a context type of `ClosedRange<double>`, whole literals are doubles:
/// `const ClosedRange<double>(-3, 0)`.
final class ClosedRange<T extends num> extends Equatable {
  const ClosedRange(this.min, this.max)
    : assert(min <= max, 'min cannot be above max.');

  final T min;
  final T max;

  /// Whether [value] is from [min] to [max].
  bool contains(T value) => value >= min && value <= max;

  /// [value], or the nearest bound when it is outside.
  T clamp(T value) => value.clamp(min, max) as T;

  @override
  List<Object?> get props => [min, max];

  @override
  String toString() => '[$min, $max]';
}
