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

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class ReplaceRequest extends $pb.GeneratedMessage {
  factory ReplaceRequest() => ReplaceRequest._();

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
}

class ReplaceResponse extends $pb.GeneratedMessage {
  factory ReplaceResponse() => ReplaceResponse._();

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
}

const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
