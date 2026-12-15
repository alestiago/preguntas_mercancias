import 'package:equatable/equatable.dart';

/// A price as a store charges it: in the user's currency, already formatted
/// for their country.
///
/// Prices always come from the store, never from the app: they differ by
/// country and stores change them without a release.
final class StorePrice extends Equatable {
  const StorePrice({
    required this.formatted,
    required this.amountMicros,
    required this.currencyCode,
  });

  /// The price as the store formats it, such as "9,99 €". Shown as is.
  final String formatted;

  /// The amount in millionths of the currency unit: 9,99 € is 9990000. For
  /// comparing prices and for analytics, never for display.
  final int amountMicros;

  /// The ISO 4217 code, such as "EUR".
  final String currencyCode;

  @override
  List<Object?> get props => [formatted, amountMicros, currencyCode];
}
