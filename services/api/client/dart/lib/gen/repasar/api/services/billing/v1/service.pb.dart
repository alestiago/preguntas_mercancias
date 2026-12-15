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

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class BillingServiceApi {
  final $pb.RpcClient _client;

  BillingServiceApi(this._client);

  $async.Future<$0.GetOfferResponse> getOffer(
          $pb.ClientContext? ctx, $0.GetOfferRequest request) =>
      _client.invoke<$0.GetOfferResponse>(
          ctx, 'BillingService', 'GetOffer', request, $0.GetOfferResponse());
  $async.Future<$1.CreateCheckoutResponse> createCheckout(
          $pb.ClientContext? ctx, $1.CreateCheckoutRequest request) =>
      _client.invoke<$1.CreateCheckoutResponse>(ctx, 'BillingService',
          'CreateCheckout', request, $1.CreateCheckoutResponse());
}
