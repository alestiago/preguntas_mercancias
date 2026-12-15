//
//  Generated code. Do not modify.
//  source: repasar/api/services/billing/v1/service.proto
//

import "package:connectrpc/connect.dart" as connect;

import "get_offer.pb.dart" as repasarapiservicesbillingv1get_offer;
import "create_checkout.pb.dart" as repasarapiservicesbillingv1create_checkout;

abstract final class BillingService {
  /// Fully-qualified name of the BillingService service.
  static const name = 'repasar.api.services.billing.v1.BillingService';

  static const getOffer = connect.Spec(
    '/$name/GetOffer',
    connect.StreamType.unary,
    repasarapiservicesbillingv1get_offer.GetOfferRequest.new,
    repasarapiservicesbillingv1get_offer.GetOfferResponse.new,
  );

  static const createCheckout = connect.Spec(
    '/$name/CreateCheckout',
    connect.StreamType.unary,
    repasarapiservicesbillingv1create_checkout.CreateCheckoutRequest.new,
    repasarapiservicesbillingv1create_checkout.CreateCheckoutResponse.new,
  );
}
