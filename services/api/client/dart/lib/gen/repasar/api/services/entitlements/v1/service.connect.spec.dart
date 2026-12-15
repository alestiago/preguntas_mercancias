//
//  Generated code. Do not modify.
//  source: repasar/api/services/entitlements/v1/service.proto
//

import "package:connectrpc/connect.dart" as connect;

import "get_entitlements.pb.dart"
    as repasarapiservicesentitlementsv1get_entitlements;

abstract final class EntitlementsService {
  /// Fully-qualified name of the EntitlementsService service.
  static const name =
      'repasar.api.services.entitlements.v1.EntitlementsService';

  static const getEntitlements = connect.Spec(
    '/$name/GetEntitlements',
    connect.StreamType.unary,
    repasarapiservicesentitlementsv1get_entitlements.GetEntitlementsRequest.new,
    repasarapiservicesentitlementsv1get_entitlements
        .GetEntitlementsResponse
        .new,
  );
}
