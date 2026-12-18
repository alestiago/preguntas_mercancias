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
  factory CreateCheckoutRequest({
    $core.String? bankId,
    $core.String? productId,
    $core.String? requestId,
  }) {
    final result = CreateCheckoutRequest._();
    if (bankId != null) result.bankId = bankId;
    if (productId != null) result.productId = productId;
    if (requestId != null) result.requestId = requestId;
    return result;
  }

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
    ..aOS(1, _omitFieldNames ? '' : 'bankId')
    ..aOS(2, _omitFieldNames ? '' : 'productId')
    ..aOS(3, _omitFieldNames ? '' : 'requestId')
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

  @$pb.TagNumber(1)
  $core.String get bankId => $_getSZ(0);
  @$pb.TagNumber(1)
  set bankId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBankId() => $_has(0);
  @$pb.TagNumber(1)
  void clearBankId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get productId => $_getSZ(1);
  @$pb.TagNumber(2)
  set productId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProductId() => $_has(1);
  @$pb.TagNumber(2)
  void clearProductId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get requestId => $_getSZ(2);
  @$pb.TagNumber(3)
  set requestId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRequestId() => $_has(2);
  @$pb.TagNumber(3)
  void clearRequestId() => $_clearField(3);
}

class CreateCheckoutResponse extends $pb.GeneratedMessage {
  factory CreateCheckoutResponse({
    $core.String? orderId,
    $core.String? checkoutUrl,
  }) {
    final result = CreateCheckoutResponse._();
    if (orderId != null) result.orderId = orderId;
    if (checkoutUrl != null) result.checkoutUrl = checkoutUrl;
    return result;
  }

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
    ..aOS(1, _omitFieldNames ? '' : 'orderId')
    ..aOS(2, _omitFieldNames ? '' : 'checkoutUrl')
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

  @$pb.TagNumber(1)
  $core.String get orderId => $_getSZ(0);
  @$pb.TagNumber(1)
  set orderId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOrderId() => $_has(0);
  @$pb.TagNumber(1)
  void clearOrderId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get checkoutUrl => $_getSZ(1);
  @$pb.TagNumber(2)
  set checkoutUrl($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCheckoutUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearCheckoutUrl() => $_clearField(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
