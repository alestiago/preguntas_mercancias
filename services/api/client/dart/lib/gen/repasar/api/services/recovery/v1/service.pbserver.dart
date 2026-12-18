// This is a generated file - do not edit.
//
// Generated from repasar/api/services/recovery/v1/service.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'confirm_recovery.pb.dart' as $1;
import 'service.pbjson.dart';
import 'start_recovery.pb.dart' as $0;

export 'service.pb.dart';

abstract class RecoveryServiceBase extends $pb.GeneratedService {
  $async.Future<$0.StartRecoveryResponse> startRecovery(
      $pb.ServerContext ctx, $0.StartRecoveryRequest request);
  $async.Future<$1.ConfirmRecoveryResponse> confirmRecovery(
      $pb.ServerContext ctx, $1.ConfirmRecoveryRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'StartRecovery':
        return $0.StartRecoveryRequest();
      case 'ConfirmRecovery':
        return $1.ConfirmRecoveryRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'StartRecovery':
        return startRecovery(ctx, request as $0.StartRecoveryRequest);
      case 'ConfirmRecovery':
        return confirmRecovery(ctx, request as $1.ConfirmRecoveryRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => RecoveryServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => RecoveryServiceBase$messageJson;
}
