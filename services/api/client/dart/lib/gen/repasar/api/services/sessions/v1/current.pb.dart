// This is a generated file - do not edit.
//
// Generated from repasar/api/services/sessions/v1/current.proto.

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

class CurrentRequest extends $pb.GeneratedMessage {
  factory CurrentRequest() => CurrentRequest._();

  CurrentRequest._();

  factory CurrentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CurrentRequest()..mergeFromBuffer(data, registry);
  factory CurrentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CurrentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CurrentRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: CurrentRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CurrentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CurrentRequest copyWith(void Function(CurrentRequest) updates) =>
      super.copyWith((message) => updates(message as CurrentRequest))
          as CurrentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CurrentRequest() / CurrentRequest.new instead')
  static CurrentRequest create() => CurrentRequest._();
  static $pb.GeneratedMessage $_createMessage() => CurrentRequest._();
  @$core.override
  CurrentRequest createEmptyInstance() => CurrentRequest._();
  @$core.pragma('dart2js:noInline')
  static CurrentRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CurrentRequest>(
          CurrentRequest.$_createMessage);
  static CurrentRequest? _defaultInstance;
}

class CurrentResponse extends $pb.GeneratedMessage {
  factory CurrentResponse({
    $0.Session? session,
  }) {
    final result = CurrentResponse._();
    if (session != null) result.session = session;
    return result;
  }

  CurrentResponse._();

  factory CurrentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CurrentResponse()..mergeFromBuffer(data, registry);
  factory CurrentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CurrentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CurrentResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: CurrentResponse.$_createMessage)
    ..aOM<$0.Session>(1, _omitFieldNames ? '' : 'session',
        subBuilder: $0.Session.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CurrentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CurrentResponse copyWith(void Function(CurrentResponse) updates) =>
      super.copyWith((message) => updates(message as CurrentResponse))
          as CurrentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CurrentResponse() / CurrentResponse.new instead')
  static CurrentResponse create() => CurrentResponse._();
  static $pb.GeneratedMessage $_createMessage() => CurrentResponse._();
  @$core.override
  CurrentResponse createEmptyInstance() => CurrentResponse._();
  @$core.pragma('dart2js:noInline')
  static CurrentResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CurrentResponse>(
          CurrentResponse.$_createMessage);
  static CurrentResponse? _defaultInstance;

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
