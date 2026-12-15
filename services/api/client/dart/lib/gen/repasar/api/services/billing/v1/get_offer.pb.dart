// This is a generated file - do not edit.
//
// Generated from repasar/api/services/billing/v1/get_offer.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class GetOfferRequest extends $pb.GeneratedMessage {
  factory GetOfferRequest() => GetOfferRequest._();

  GetOfferRequest._();

  factory GetOfferRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetOfferRequest()..mergeFromBuffer(data, registry);
  factory GetOfferRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetOfferRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetOfferRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.billing.v1'),
      createEmptyInstance: GetOfferRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetOfferRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetOfferRequest copyWith(void Function(GetOfferRequest) updates) =>
      super.copyWith((message) => updates(message as GetOfferRequest))
          as GetOfferRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetOfferRequest() / GetOfferRequest.new instead')
  static GetOfferRequest create() => GetOfferRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetOfferRequest._();
  @$core.override
  GetOfferRequest createEmptyInstance() => GetOfferRequest._();
  @$core.pragma('dart2js:noInline')
  static GetOfferRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetOfferRequest>(
          GetOfferRequest.$_createMessage);
  static GetOfferRequest? _defaultInstance;
}

class GetOfferResponse extends $pb.GeneratedMessage {
  factory GetOfferResponse() => GetOfferResponse._();

  GetOfferResponse._();

  factory GetOfferResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetOfferResponse()..mergeFromBuffer(data, registry);
  factory GetOfferResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetOfferResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetOfferResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.billing.v1'),
      createEmptyInstance: GetOfferResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetOfferResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetOfferResponse copyWith(void Function(GetOfferResponse) updates) =>
      super.copyWith((message) => updates(message as GetOfferResponse))
          as GetOfferResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetOfferResponse() / GetOfferResponse.new instead')
  static GetOfferResponse create() => GetOfferResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetOfferResponse._();
  @$core.override
  GetOfferResponse createEmptyInstance() => GetOfferResponse._();
  @$core.pragma('dart2js:noInline')
  static GetOfferResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetOfferResponse>(
          GetOfferResponse.$_createMessage);
  static GetOfferResponse? _defaultInstance;
}

const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
