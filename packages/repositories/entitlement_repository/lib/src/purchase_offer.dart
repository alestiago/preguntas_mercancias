import 'package:equatable/equatable.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

import 'affiliate.dart';
import 'store_price.dart';

/// What buying an [Entitlement] costs this user now, on this store.
///
/// Features show it and hand it back to `EntitlementRepository.buy`; only the
/// repository's implementation creates one.
final class PurchaseOffer extends Equatable {
  PurchaseOffer({
    required this.id,
    required this.entitlement,
    required this.price,
    this.regularPrice,
    this.affiliate,
  }) : assert(
         regularPrice == null ||
             (regularPrice.currencyCode == price.currencyCode &&
                 regularPrice.amountMicros > price.amountMicros),
         'A regular price is higher than the price, in the same currency.',
       );

  /// The implementation's reference to the store's product and offer. Opaque
  /// to features.
  final String id;

  final Entitlement entitlement;

  /// What the store will charge, as far as is known before its payment sheet.
  final StorePrice price;

  /// The price without the discount, shown struck through, when [price] is
  /// discounted.
  final StorePrice? regularPrice;

  /// The affiliate whose code is applied, if any.
  ///
  /// Where a store applies the discount only in its own payment sheet (App
  /// Store offer codes), [price] is the regular price and [regularPrice] is
  /// null; the affiliate's `Affiliate.discountPercent` says what to expect.
  final Affiliate? affiliate;

  /// Whether [price] already includes a discount.
  bool get isDiscounted => regularPrice != null;

  @override
  List<Object?> get props => [id, entitlement, price, regularPrice, affiliate];
}
