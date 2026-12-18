// This is a generated file - do not edit.
//
// Generated from repasar/api/services/sessions/v1/replace.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'types.pb.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class ReplaceRequest extends $pb.GeneratedMessage {
  factory ReplaceRequest({
    $0.Device? device,
    $core.String? challenge,
    $core.String? bankId,
  }) {
    final result = ReplaceRequest._();
    if (device != null) result.device = device;
    if (challenge != null) result.challenge = challenge;
    if (bankId != null) result.bankId = bankId;
    return result;
  }

  ReplaceRequest._();

  factory ReplaceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReplaceRequest()..mergeFromBuffer(data, registry);
  factory ReplaceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReplaceRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReplaceRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: ReplaceRequest.$_createMessage)
    ..aOM<$0.Device>(1, _omitFieldNames ? '' : 'device',
        subBuilder: $0.Device.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'challenge')
    ..aOS(3, _omitFieldNames ? '' : 'bankId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReplaceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReplaceRequest copyWith(void Function(ReplaceRequest) updates) =>
      super.copyWith((message) => updates(message as ReplaceRequest))
          as ReplaceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReplaceRequest() / ReplaceRequest.new instead')
  static ReplaceRequest create() => ReplaceRequest._();
  static $pb.GeneratedMessage $_createMessage() => ReplaceRequest._();
  @$core.override
  ReplaceRequest createEmptyInstance() => ReplaceRequest._();
  @$core.pragma('dart2js:noInline')
  static ReplaceRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReplaceRequest>(
          ReplaceRequest.$_createMessage);
  static ReplaceRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $0.Device get device => $_getN(0);
  @$pb.TagNumber(1)
  set device($0.Device value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasDevice() => $_has(0);
  @$pb.TagNumber(1)
  void clearDevice() => $_clearField(1);
  @$pb.TagNumber(1)
  $0.Device ensureDevice() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get challenge => $_getSZ(1);
  @$pb.TagNumber(2)
  set challenge($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasChallenge() => $_has(1);
  @$pb.TagNumber(2)
  void clearChallenge() => $_clearField(2);

  /// Must match the Open call that returned the challenge.
  @$pb.TagNumber(3)
  $core.String get bankId => $_getSZ(2);
  @$pb.TagNumber(3)
  set bankId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBankId() => $_has(2);
  @$pb.TagNumber(3)
  void clearBankId() => $_clearField(3);
}

class ReplaceResponse extends $pb.GeneratedMessage {
  factory ReplaceResponse({
    $0.Session? session,
  }) {
    final result = ReplaceResponse._();
    if (session != null) result.session = session;
    return result;
  }

  ReplaceResponse._();

  factory ReplaceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReplaceResponse()..mergeFromBuffer(data, registry);
  factory ReplaceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReplaceResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReplaceResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: ReplaceResponse.$_createMessage)
    ..aOM<$0.Session>(1, _omitFieldNames ? '' : 'session',
        subBuilder: $0.Session.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReplaceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReplaceResponse copyWith(void Function(ReplaceResponse) updates) =>
      super.copyWith((message) => updates(message as ReplaceResponse))
          as ReplaceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReplaceResponse() / ReplaceResponse.new instead')
  static ReplaceResponse create() => ReplaceResponse._();
  static $pb.GeneratedMessage $_createMessage() => ReplaceResponse._();
  @$core.override
  ReplaceResponse createEmptyInstance() => ReplaceResponse._();
  @$core.pragma('dart2js:noInline')
  static ReplaceResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReplaceResponse>(
          ReplaceResponse.$_createMessage);
  static ReplaceResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $0.Session get session => $_getN(0);
  @$pb.TagNumber(1)
  set session($0.Session value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSession() => $_has(0);
  @$pb.TagNumber(1)
  void clearSession() => $_clearField(1);
  @$pb.TagNumber(1)
  $0.Session ensureSession() => $_ensure(0);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
