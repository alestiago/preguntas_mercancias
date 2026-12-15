// This is a generated file - do not edit.
//
// Generated from repasar/api/services/billing/v1/create_checkout.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class CreateCheckoutRequest extends $pb.GeneratedMessage {
  factory CreateCheckoutRequest() => CreateCheckoutRequest._();

  CreateCheckoutRequest._();

  factory CreateCheckoutRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCheckoutRequest()..mergeFromBuffer(data, registry);
  factory CreateCheckoutRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCheckoutRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateCheckoutRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.billing.v1'),
      createEmptyInstance: CreateCheckoutRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCheckoutRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCheckoutRequest copyWith(
          void Function(CreateCheckoutRequest) updates) =>
      super.copyWith((message) => updates(message as CreateCheckoutRequest))
          as CreateCheckoutRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateCheckoutRequest() / CreateCheckoutRequest.new instead')
  static CreateCheckoutRequest create() => CreateCheckoutRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateCheckoutRequest._();
  @$core.override
  CreateCheckoutRequest createEmptyInstance() => CreateCheckoutRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateCheckoutRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateCheckoutRequest>(
          CreateCheckoutRequest.$_createMessage);
  static CreateCheckoutRequest? _defaultInstance;
}

class CreateCheckoutResponse extends $pb.GeneratedMessage {
  factory CreateCheckoutResponse() => CreateCheckoutResponse._();

  CreateCheckoutResponse._();

  factory CreateCheckoutResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCheckoutResponse()..mergeFromBuffer(data, registry);
  factory CreateCheckoutResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCheckoutResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateCheckoutResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.billing.v1'),
      createEmptyInstance: CreateCheckoutResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCheckoutResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCheckoutResponse copyWith(
          void Function(CreateCheckoutResponse) updates) =>
      super.copyWith((message) => updates(message as CreateCheckoutResponse))
          as CreateCheckoutResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateCheckoutResponse() / CreateCheckoutResponse.new instead')
  static CreateCheckoutResponse create() => CreateCheckoutResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateCheckoutResponse._();
  @$core.override
  CreateCheckoutResponse createEmptyInstance() => CreateCheckoutResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateCheckoutResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateCheckoutResponse>(
          CreateCheckoutResponse.$_createMessage);
  static CreateCheckoutResponse? _defaultInstance;
}

const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
