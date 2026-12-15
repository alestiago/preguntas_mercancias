// This is a generated file - do not edit.
//
// Generated from repasar/api/services/entitlements/v1/service.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'get_entitlements.pb.dart' as $0;
import 'service.pbjson.dart';

export 'service.pb.dart';

abstract class EntitlementsServiceBase extends $pb.GeneratedService {
  $async.Future<$0.GetEntitlementsResponse> getEntitlements(
      $pb.ServerContext ctx, $0.GetEntitlementsRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetEntitlements':
        return $0.GetEntitlementsRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetEntitlements':
        return getEntitlements(ctx, request as $0.GetEntitlementsRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      EntitlementsServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => EntitlementsServiceBase$messageJson;
}
