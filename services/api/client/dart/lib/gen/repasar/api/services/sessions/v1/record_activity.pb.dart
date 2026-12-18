// This is a generated file - do not edit.
//
// Generated from repasar/api/services/sessions/v1/record_activity.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class RecordActivityRequest extends $pb.GeneratedMessage {
  factory RecordActivityRequest() => RecordActivityRequest._();

  RecordActivityRequest._();

  factory RecordActivityRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordActivityRequest()..mergeFromBuffer(data, registry);
  factory RecordActivityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordActivityRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordActivityRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: RecordActivityRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordActivityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordActivityRequest copyWith(
          void Function(RecordActivityRequest) updates) =>
      super.copyWith((message) => updates(message as RecordActivityRequest))
          as RecordActivityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordActivityRequest() / RecordActivityRequest.new instead')
  static RecordActivityRequest create() => RecordActivityRequest._();
  static $pb.GeneratedMessage $_createMessage() => RecordActivityRequest._();
  @$core.override
  RecordActivityRequest createEmptyInstance() => RecordActivityRequest._();
  @$core.pragma('dart2js:noInline')
  static RecordActivityRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordActivityRequest>(
          RecordActivityRequest.$_createMessage);
  static RecordActivityRequest? _defaultInstance;
}

class RecordActivityResponse extends $pb.GeneratedMessage {
  factory RecordActivityResponse({
    $core.bool? updated,
  }) {
    final result = RecordActivityResponse._();
    if (updated != null) result.updated = updated;
    return result;
  }

  RecordActivityResponse._();

  factory RecordActivityResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordActivityResponse()..mergeFromBuffer(data, registry);
  factory RecordActivityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordActivityResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordActivityResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: RecordActivityResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'updated')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordActivityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordActivityResponse copyWith(
          void Function(RecordActivityResponse) updates) =>
      super.copyWith((message) => updates(message as RecordActivityResponse))
          as RecordActivityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordActivityResponse() / RecordActivityResponse.new instead')
  static RecordActivityResponse create() => RecordActivityResponse._();
  static $pb.GeneratedMessage $_createMessage() => RecordActivityResponse._();
  @$core.override
  RecordActivityResponse createEmptyInstance() => RecordActivityResponse._();
  @$core.pragma('dart2js:noInline')
  static RecordActivityResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordActivityResponse>(
          RecordActivityResponse.$_createMessage);
  static RecordActivityResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get updated => $_getBF(0);
  @$pb.TagNumber(1)
  set updated($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUpdated() => $_has(0);
  @$pb.TagNumber(1)
  void clearUpdated() => $_clearField(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
