// This is a generated file - do not edit.
//
// Generated from repasar/api/services/sessions/v1/open.proto.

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

class OpenRequest extends $pb.GeneratedMessage {
  factory OpenRequest({
    $0.Device? device,
    $core.String? bankId,
  }) {
    final result = OpenRequest._();
    if (device != null) result.device = device;
    if (bankId != null) result.bankId = bankId;
    return result;
  }

  OpenRequest._();

  factory OpenRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenRequest()..mergeFromBuffer(data, registry);
  factory OpenRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpenRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: OpenRequest.$_createMessage)
    ..aOM<$0.Device>(1, _omitFieldNames ? '' : 'device',
        subBuilder: $0.Device.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'bankId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenRequest copyWith(void Function(OpenRequest) updates) =>
      super.copyWith((message) => updates(message as OpenRequest))
          as OpenRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpenRequest() / OpenRequest.new instead')
  static OpenRequest create() => OpenRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpenRequest._();
  @$core.override
  OpenRequest createEmptyInstance() => OpenRequest._();
  @$core.pragma('dart2js:noInline')
  static OpenRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpenRequest>(
          OpenRequest.$_createMessage);
  static OpenRequest? _defaultInstance;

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

  /// The product whose device limit the session counts against.
  @$pb.TagNumber(2)
  $core.String get bankId => $_getSZ(1);
  @$pb.TagNumber(2)
  set bankId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBankId() => $_has(1);
  @$pb.TagNumber(2)
  void clearBankId() => $_clearField(2);
}

enum OpenResponse_Result { session, limit, notSet }

class OpenResponse extends $pb.GeneratedMessage {
  factory OpenResponse({
    $0.Session? session,
    $0.SessionLimit? limit,
  }) {
    final result = OpenResponse._();
    if (session != null) result.session = session;
    if (limit != null) result.limit = limit;
    return result;
  }

  OpenResponse._();

  factory OpenResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenResponse()..mergeFromBuffer(data, registry);
  factory OpenResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenResponse()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, OpenResponse_Result>
      _OpenResponse_ResultByTag = {
    1: OpenResponse_Result.session,
    2: OpenResponse_Result.limit,
    0: OpenResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpenResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: OpenResponse.$_createMessage)
    ..oo(0, [1, 2])
    ..aOM<$0.Session>(1, _omitFieldNames ? '' : 'session',
        subBuilder: $0.Session.$_createMessage)
    ..aOM<$0.SessionLimit>(2, _omitFieldNames ? '' : 'limit',
        subBuilder: $0.SessionLimit.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenResponse copyWith(void Function(OpenResponse) updates) =>
      super.copyWith((message) => updates(message as OpenResponse))
          as OpenResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpenResponse() / OpenResponse.new instead')
  static OpenResponse create() => OpenResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpenResponse._();
  @$core.override
  OpenResponse createEmptyInstance() => OpenResponse._();
  @$core.pragma('dart2js:noInline')
  static OpenResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpenResponse>(
          OpenResponse.$_createMessage);
  static OpenResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  OpenResponse_Result whichResult() =>
      _OpenResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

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

  @$pb.TagNumber(2)
  $0.SessionLimit get limit => $_getN(1);
  @$pb.TagNumber(2)
  set limit($0.SessionLimit value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasLimit() => $_has(1);
  @$pb.TagNumber(2)
  void clearLimit() => $_clearField(2);
  @$pb.TagNumber(2)
  $0.SessionLimit ensureLimit() => $_ensure(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
