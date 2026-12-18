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
import 'start_recovery.pb.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class RecoveryServiceApi {
  final $pb.RpcClient _client;

  RecoveryServiceApi(this._client);

  $async.Future<$0.StartRecoveryResponse> startRecovery(
          $pb.ClientContext? ctx, $0.StartRecoveryRequest request) =>
      _client.invoke<$0.StartRecoveryResponse>(ctx, 'RecoveryService',
          'StartRecovery', request, $0.StartRecoveryResponse());
  $async.Future<$1.ConfirmRecoveryResponse> confirmRecovery(
          $pb.ClientContext? ctx, $1.ConfirmRecoveryRequest request) =>
      _client.invoke<$1.ConfirmRecoveryResponse>(ctx, 'RecoveryService',
          'ConfirmRecovery', request, $1.ConfirmRecoveryResponse());
}
