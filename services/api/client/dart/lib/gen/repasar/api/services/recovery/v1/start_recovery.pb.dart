// This is a generated file - do not edit.
//
// Generated from repasar/api/services/recovery/v1/start_recovery.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class StartRecoveryRequest extends $pb.GeneratedMessage {
  factory StartRecoveryRequest({
    $core.String? email,
    $core.String? bankId,
  }) {
    final result = StartRecoveryRequest._();
    if (email != null) result.email = email;
    if (bankId != null) result.bankId = bankId;
    return result;
  }

  StartRecoveryRequest._();

  factory StartRecoveryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartRecoveryRequest()..mergeFromBuffer(data, registry);
  factory StartRecoveryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartRecoveryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartRecoveryRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.recovery.v1'),
      createEmptyInstance: StartRecoveryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'bankId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartRecoveryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartRecoveryRequest copyWith(void Function(StartRecoveryRequest) updates) =>
      super.copyWith((message) => updates(message as StartRecoveryRequest))
          as StartRecoveryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StartRecoveryRequest() / StartRecoveryRequest.new instead')
  static StartRecoveryRequest create() => StartRecoveryRequest._();
  static $pb.GeneratedMessage $_createMessage() => StartRecoveryRequest._();
  @$core.override
  StartRecoveryRequest createEmptyInstance() => StartRecoveryRequest._();
  @$core.pragma('dart2js:noInline')
  static StartRecoveryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartRecoveryRequest>(
          StartRecoveryRequest.$_createMessage);
  static StartRecoveryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get bankId => $_getSZ(1);
  @$pb.TagNumber(2)
  set bankId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBankId() => $_has(1);
  @$pb.TagNumber(2)
  void clearBankId() => $_clearField(2);
}

class StartRecoveryResponse extends $pb.GeneratedMessage {
  factory StartRecoveryResponse({
    $core.String? requestId,
  }) {
    final result = StartRecoveryResponse._();
    if (requestId != null) result.requestId = requestId;
    return result;
  }

  StartRecoveryResponse._();

  factory StartRecoveryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartRecoveryResponse()..mergeFromBuffer(data, registry);
  factory StartRecoveryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartRecoveryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartRecoveryResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.recovery.v1'),
      createEmptyInstance: StartRecoveryResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'requestId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartRecoveryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartRecoveryResponse copyWith(
          void Function(StartRecoveryResponse) updates) =>
      super.copyWith((message) => updates(message as StartRecoveryResponse))
          as StartRecoveryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StartRecoveryResponse() / StartRecoveryResponse.new instead')
  static StartRecoveryResponse create() => StartRecoveryResponse._();
  static $pb.GeneratedMessage $_createMessage() => StartRecoveryResponse._();
  @$core.override
  StartRecoveryResponse createEmptyInstance() => StartRecoveryResponse._();
  @$core.pragma('dart2js:noInline')
  static StartRecoveryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartRecoveryResponse>(
          StartRecoveryResponse.$_createMessage);
  static StartRecoveryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get requestId => $_getSZ(0);
  @$pb.TagNumber(1)
  set requestId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequestId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequestId() => $_clearField(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
