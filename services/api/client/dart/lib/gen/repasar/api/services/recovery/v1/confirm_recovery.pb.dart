// This is a generated file - do not edit.
//
// Generated from repasar/api/services/recovery/v1/confirm_recovery.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class ConfirmRecoveryRequest extends $pb.GeneratedMessage {
  factory ConfirmRecoveryRequest({
    $core.String? requestId,
    $core.String? code,
    $core.bool? confirm,
  }) {
    final result = ConfirmRecoveryRequest._();
    if (requestId != null) result.requestId = requestId;
    if (code != null) result.code = code;
    if (confirm != null) result.confirm = confirm;
    return result;
  }

  ConfirmRecoveryRequest._();

  factory ConfirmRecoveryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmRecoveryRequest()..mergeFromBuffer(data, registry);
  factory ConfirmRecoveryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmRecoveryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmRecoveryRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.recovery.v1'),
      createEmptyInstance: ConfirmRecoveryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'requestId')
    ..aOS(2, _omitFieldNames ? '' : 'code')
    ..aOB(3, _omitFieldNames ? '' : 'confirm')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmRecoveryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmRecoveryRequest copyWith(
          void Function(ConfirmRecoveryRequest) updates) =>
      super.copyWith((message) => updates(message as ConfirmRecoveryRequest))
          as ConfirmRecoveryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmRecoveryRequest() / ConfirmRecoveryRequest.new instead')
  static ConfirmRecoveryRequest create() => ConfirmRecoveryRequest._();
  static $pb.GeneratedMessage $_createMessage() => ConfirmRecoveryRequest._();
  @$core.override
  ConfirmRecoveryRequest createEmptyInstance() => ConfirmRecoveryRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmRecoveryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmRecoveryRequest>(
          ConfirmRecoveryRequest.$_createMessage);
  static ConfirmRecoveryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get requestId => $_getSZ(0);
  @$pb.TagNumber(1)
  set requestId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequestId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequestId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get code => $_getSZ(1);
  @$pb.TagNumber(2)
  set code($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearCode() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get confirm => $_getBF(2);
  @$pb.TagNumber(3)
  set confirm($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasConfirm() => $_has(2);
  @$pb.TagNumber(3)
  void clearConfirm() => $_clearField(3);
}

class ConfirmRecoveryResponse extends $pb.GeneratedMessage {
  factory ConfirmRecoveryResponse({
    $core.bool? requiresReview,
  }) {
    final result = ConfirmRecoveryResponse._();
    if (requiresReview != null) result.requiresReview = requiresReview;
    return result;
  }

  ConfirmRecoveryResponse._();

  factory ConfirmRecoveryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmRecoveryResponse()..mergeFromBuffer(data, registry);
  factory ConfirmRecoveryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmRecoveryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmRecoveryResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.recovery.v1'),
      createEmptyInstance: ConfirmRecoveryResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'requiresReview')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmRecoveryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmRecoveryResponse copyWith(
          void Function(ConfirmRecoveryResponse) updates) =>
      super.copyWith((message) => updates(message as ConfirmRecoveryResponse))
          as ConfirmRecoveryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmRecoveryResponse() / ConfirmRecoveryResponse.new instead')
  static ConfirmRecoveryResponse create() => ConfirmRecoveryResponse._();
  static $pb.GeneratedMessage $_createMessage() => ConfirmRecoveryResponse._();
  @$core.override
  ConfirmRecoveryResponse createEmptyInstance() => ConfirmRecoveryResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfirmRecoveryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmRecoveryResponse>(
          ConfirmRecoveryResponse.$_createMessage);
  static ConfirmRecoveryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get requiresReview => $_getBF(0);
  @$pb.TagNumber(1)
  set requiresReview($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequiresReview() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequiresReview() => $_clearField(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
