// This is a generated file - do not edit.
//
// Generated from repasar/api/services/sessions/v1/service.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'current.pb.dart' as $2;
import 'list.pb.dart' as $3;
import 'open.pb.dart' as $0;
import 'record_activity.pb.dart' as $5;
import 'replace.pb.dart' as $1;
import 'revoke.pb.dart' as $4;
import 'service.pbjson.dart';

export 'service.pb.dart';

abstract class SessionsServiceBase extends $pb.GeneratedService {
  $async.Future<$0.OpenResponse> open(
      $pb.ServerContext ctx, $0.OpenRequest request);
  $async.Future<$1.ReplaceResponse> replace(
      $pb.ServerContext ctx, $1.ReplaceRequest request);
  $async.Future<$2.CurrentResponse> current(
      $pb.ServerContext ctx, $2.CurrentRequest request);
  $async.Future<$3.ListResponse> list(
      $pb.ServerContext ctx, $3.ListRequest request);
  $async.Future<$4.RevokeResponse> revoke(
      $pb.ServerContext ctx, $4.RevokeRequest request);
  $async.Future<$5.RecordActivityResponse> recordActivity(
      $pb.ServerContext ctx, $5.RecordActivityRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'Open':
        return $0.OpenRequest();
      case 'Replace':
        return $1.ReplaceRequest();
      case 'Current':
        return $2.CurrentRequest();
      case 'List':
        return $3.ListRequest();
      case 'Revoke':
        return $4.RevokeRequest();
      case 'RecordActivity':
        return $5.RecordActivityRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'Open':
        return open(ctx, request as $0.OpenRequest);
      case 'Replace':
        return replace(ctx, request as $1.ReplaceRequest);
      case 'Current':
        return current(ctx, request as $2.CurrentRequest);
      case 'List':
        return list(ctx, request as $3.ListRequest);
      case 'Revoke':
        return revoke(ctx, request as $4.RevokeRequest);
      case 'RecordActivity':
        return recordActivity(ctx, request as $5.RecordActivityRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => SessionsServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => SessionsServiceBase$messageJson;
}
