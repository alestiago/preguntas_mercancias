import 'package:equatable/equatable.dart';

/// Whoever brought the user to the app with a code, such as a driving school.
///
/// Offers carry the applied affiliate. Attribution and discounts are
/// planned separately (PURCHASES_PLAN.md, C04 and C05).
final class Affiliate extends Equatable {
  const Affiliate({
    required this.code,
    required this.name,
    this.discountPercent,
  }) : assert(
         discountPercent == null ||
             (discountPercent > 0 && discountPercent < 100),
         'A discount is between 1 and 99 percent.',
       );

  /// The canonical code, such as "PEPE20". It is stored user data.
  final String code;

  /// The name shown to the user, such as "Autoescuela Pepe".
  final String name;

  /// The discount the code promises, in percent, or null when it only
  /// attributes. What the store actually charges is the offer's
  /// `PurchaseOffer.price`.
  final int? discountPercent;

  @override
  List<Object?> get props => [code, name, discountPercent];
}

/// The answer to checking an affiliate code.
sealed class AffiliateCodeCheck extends Equatable {
  const AffiliateCodeCheck();

  @override
  List<Object?> get props => [];
}

/// The code is valid. Subsequent offers include [affiliate].
final class ValidAffiliateCodeCheck extends AffiliateCodeCheck {
  const ValidAffiliateCodeCheck(this.affiliate);

  final Affiliate affiliate;

  @override
  List<Object?> get props => [affiliate];
}

/// No affiliate has this code. Nothing changed.
final class UnknownAffiliateCodeCheck extends AffiliateCodeCheck {
  const UnknownAffiliateCodeCheck();
}

/// The codes could not be checked, for example offline. Nothing changed: try
/// again later.
final class UnavailableAffiliateCodeCheck extends AffiliateCodeCheck {
  const UnavailableAffiliateCodeCheck();
}
