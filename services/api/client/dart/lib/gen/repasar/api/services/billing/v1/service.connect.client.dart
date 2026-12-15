//
//  Generated code. Do not modify.
//  source: repasar/api/services/billing/v1/service.proto
//

import "package:connectrpc/connect.dart" as connect;

import "get_offer.pb.dart" as repasarapiservicesbillingv1get_offer;
import "service.connect.spec.dart" as specs;
import "create_checkout.pb.dart" as repasarapiservicesbillingv1create_checkout;

extension type BillingServiceClient(connect.Transport _transport) {
  Future<repasarapiservicesbillingv1get_offer.GetOfferResponse> getOffer(
    repasarapiservicesbillingv1get_offer.GetOfferRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.BillingService.getOffer,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<repasarapiservicesbillingv1create_checkout.CreateCheckoutResponse>
  createCheckout(
    repasarapiservicesbillingv1create_checkout.CreateCheckoutRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.BillingService.createCheckout,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
