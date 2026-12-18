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

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class SessionsServiceApi {
  final $pb.RpcClient _client;

  SessionsServiceApi(this._client);

  $async.Future<$0.OpenResponse> open(
          $pb.ClientContext? ctx, $0.OpenRequest request) =>
      _client.invoke<$0.OpenResponse>(
          ctx, 'SessionsService', 'Open', request, $0.OpenResponse());
  $async.Future<$1.ReplaceResponse> replace(
          $pb.ClientContext? ctx, $1.ReplaceRequest request) =>
      _client.invoke<$1.ReplaceResponse>(
          ctx, 'SessionsService', 'Replace', request, $1.ReplaceResponse());
  $async.Future<$2.CurrentResponse> current(
          $pb.ClientContext? ctx, $2.CurrentRequest request) =>
      _client.invoke<$2.CurrentResponse>(
          ctx, 'SessionsService', 'Current', request, $2.CurrentResponse());
  $async.Future<$3.ListResponse> list(
          $pb.ClientContext? ctx, $3.ListRequest request) =>
      _client.invoke<$3.ListResponse>(
          ctx, 'SessionsService', 'List', request, $3.ListResponse());
  $async.Future<$4.RevokeResponse> revoke(
          $pb.ClientContext? ctx, $4.RevokeRequest request) =>
      _client.invoke<$4.RevokeResponse>(
          ctx, 'SessionsService', 'Revoke', request, $4.RevokeResponse());
  $async.Future<$5.RecordActivityResponse> recordActivity(
          $pb.ClientContext? ctx, $5.RecordActivityRequest request) =>
      _client.invoke<$5.RecordActivityResponse>(ctx, 'SessionsService',
          'RecordActivity', request, $5.RecordActivityResponse());
}
