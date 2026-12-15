// This is a generated file - do not edit.
//
// Generated from repasar/api/services/entitlements/v1/get_entitlements.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class GetEntitlementsRequest extends $pb.GeneratedMessage {
  factory GetEntitlementsRequest() => GetEntitlementsRequest._();

  GetEntitlementsRequest._();

  factory GetEntitlementsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetEntitlementsRequest()..mergeFromBuffer(data, registry);
  factory GetEntitlementsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetEntitlementsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetEntitlementsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.entitlements.v1'),
      createEmptyInstance: GetEntitlementsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetEntitlementsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetEntitlementsRequest copyWith(
          void Function(GetEntitlementsRequest) updates) =>
      super.copyWith((message) => updates(message as GetEntitlementsRequest))
          as GetEntitlementsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetEntitlementsRequest() / GetEntitlementsRequest.new instead')
  static GetEntitlementsRequest create() => GetEntitlementsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetEntitlementsRequest._();
  @$core.override
  GetEntitlementsRequest createEmptyInstance() => GetEntitlementsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetEntitlementsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetEntitlementsRequest>(
          GetEntitlementsRequest.$_createMessage);
  static GetEntitlementsRequest? _defaultInstance;
}

class GetEntitlementsResponse extends $pb.GeneratedMessage {
  factory GetEntitlementsResponse() => GetEntitlementsResponse._();

  GetEntitlementsResponse._();

  factory GetEntitlementsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetEntitlementsResponse()..mergeFromBuffer(data, registry);
  factory GetEntitlementsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetEntitlementsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetEntitlementsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.entitlements.v1'),
      createEmptyInstance: GetEntitlementsResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetEntitlementsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetEntitlementsResponse copyWith(
          void Function(GetEntitlementsResponse) updates) =>
      super.copyWith((message) => updates(message as GetEntitlementsResponse))
          as GetEntitlementsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetEntitlementsResponse() / GetEntitlementsResponse.new instead')
  static GetEntitlementsResponse create() => GetEntitlementsResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetEntitlementsResponse._();
  @$core.override
  GetEntitlementsResponse createEmptyInstance() => GetEntitlementsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetEntitlementsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetEntitlementsResponse>(
          GetEntitlementsResponse.$_createMessage);
  static GetEntitlementsResponse? _defaultInstance;
}

const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
