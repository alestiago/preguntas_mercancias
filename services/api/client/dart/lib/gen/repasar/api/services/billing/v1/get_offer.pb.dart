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
  factory GetOfferRequest({
    $core.String? bankId,
    $core.String? productId,
  }) {
    final result = GetOfferRequest._();
    if (bankId != null) result.bankId = bankId;
    if (productId != null) result.productId = productId;
    return result;
  }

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
    ..aOS(1, _omitFieldNames ? '' : 'bankId')
    ..aOS(2, _omitFieldNames ? '' : 'productId')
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
}

class GetOfferResponse extends $pb.GeneratedMessage {
  factory GetOfferResponse({
    $core.String? bankId,
    $core.String? productId,
    $core.int? amountMinor,
    $core.String? currency,
    $core.int? durationDays,
  }) {
    final result = GetOfferResponse._();
    if (bankId != null) result.bankId = bankId;
    if (productId != null) result.productId = productId;
    if (amountMinor != null) result.amountMinor = amountMinor;
    if (currency != null) result.currency = currency;
    if (durationDays != null) result.durationDays = durationDays;
    return result;
  }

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
    ..aOS(1, _omitFieldNames ? '' : 'bankId')
    ..aOS(2, _omitFieldNames ? '' : 'productId')
    ..aI(3, _omitFieldNames ? '' : 'amountMinor',
        fieldType: $pb.PbFieldType.OU3)
    ..aOS(4, _omitFieldNames ? '' : 'currency')
    ..aI(5, _omitFieldNames ? '' : 'durationDays',
        fieldType: $pb.PbFieldType.OU3)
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
  $core.int get amountMinor => $_getIZ(2);
  @$pb.TagNumber(3)
  set amountMinor($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAmountMinor() => $_has(2);
  @$pb.TagNumber(3)
  void clearAmountMinor() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get currency => $_getSZ(3);
  @$pb.TagNumber(4)
  set currency($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCurrency() => $_has(3);
  @$pb.TagNumber(4)
  void clearCurrency() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get durationDays => $_getIZ(4);
  @$pb.TagNumber(5)
  set durationDays($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDurationDays() => $_has(4);
  @$pb.TagNumber(5)
  void clearDurationDays() => $_clearField(5);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
