//
//  Generated code. Do not modify.
//  source: repasar/api/services/entitlements/v1/service.proto
//

import "package:connectrpc/connect.dart" as connect;

import "get_entitlements.pb.dart"
    as repasarapiservicesentitlementsv1get_entitlements;
import "service.connect.spec.dart" as specs;

extension type EntitlementsServiceClient(connect.Transport _transport) {
  Future<
    repasarapiservicesentitlementsv1get_entitlements.GetEntitlementsResponse
  >
  getEntitlements(
    repasarapiservicesentitlementsv1get_entitlements.GetEntitlementsRequest
    input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.EntitlementsService.getEntitlements,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
