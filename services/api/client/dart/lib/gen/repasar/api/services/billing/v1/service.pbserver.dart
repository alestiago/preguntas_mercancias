// This is a generated file - do not edit.
//
// Generated from repasar/api/services/billing/v1/service.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'create_checkout.pb.dart' as $1;
import 'get_offer.pb.dart' as $0;
import 'service.pbjson.dart';

export 'service.pb.dart';

abstract class BillingServiceBase extends $pb.GeneratedService {
  $async.Future<$0.GetOfferResponse> getOffer(
      $pb.ServerContext ctx, $0.GetOfferRequest request);
  $async.Future<$1.CreateCheckoutResponse> createCheckout(
      $pb.ServerContext ctx, $1.CreateCheckoutRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetOffer':
        return $0.GetOfferRequest();
      case 'CreateCheckout':
        return $1.CreateCheckoutRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetOffer':
        return getOffer(ctx, request as $0.GetOfferRequest);
      case 'CreateCheckout':
        return createCheckout(ctx, request as $1.CreateCheckoutRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => BillingServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => BillingServiceBase$messageJson;
}
