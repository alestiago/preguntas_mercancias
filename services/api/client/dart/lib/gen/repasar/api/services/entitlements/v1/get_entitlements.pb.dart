// This is a generated file - do not edit.
//
// Generated from repasar/api/services/entitlements/v1/get_entitlements.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class GetEntitlementsRequest extends $pb.GeneratedMessage {
  factory GetEntitlementsRequest({
    $core.String? bankId,
  }) {
    final result = GetEntitlementsRequest._();
    if (bankId != null) result.bankId = bankId;
    return result;
  }

  GetEntitlementsRequest._();

  factory GetEntitlementsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetEntitlementsRequest()..mergeFromBuffer(data, registry);
  factory GetEntitlementsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetEntitlementsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetEntitlementsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.entitlements.v1'),
      createEmptyInstance: GetEntitlementsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'bankId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetEntitlementsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetEntitlementsRequest copyWith(
          void Function(GetEntitlementsRequest) updates) =>
      super.copyWith((message) => updates(message as GetEntitlementsRequest))
          as GetEntitlementsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetEntitlementsRequest() / GetEntitlementsRequest.new instead')
  static GetEntitlementsRequest create() => GetEntitlementsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetEntitlementsRequest._();
  @$core.override
  GetEntitlementsRequest createEmptyInstance() => GetEntitlementsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetEntitlementsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetEntitlementsRequest>(
          GetEntitlementsRequest.$_createMessage);
  static GetEntitlementsRequest? _defaultInstance;

  /// Empty for every bank the account holds Premium in.
  @$pb.TagNumber(1)
  $core.String get bankId => $_getSZ(0);
  @$pb.TagNumber(1)
  set bankId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBankId() => $_has(0);
  @$pb.TagNumber(1)
  void clearBankId() => $_clearField(1);
}

class GetEntitlementsResponse_Grant extends $pb.GeneratedMessage {
  factory GetEntitlementsResponse_Grant({
    $core.String? purchaseId,
    $core.String? productId,
    $fixnum.Int64? paidAtMs,
    $fixnum.Int64? expiresAtMs,
    $core.String? bankId,
  }) {
    final result = GetEntitlementsResponse_Grant._();
    if (purchaseId != null) result.purchaseId = purchaseId;
    if (productId != null) result.productId = productId;
    if (paidAtMs != null) result.paidAtMs = paidAtMs;
    if (expiresAtMs != null) result.expiresAtMs = expiresAtMs;
    if (bankId != null) result.bankId = bankId;
    return result;
  }

  GetEntitlementsResponse_Grant._();

  factory GetEntitlementsResponse_Grant.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetEntitlementsResponse_Grant()..mergeFromBuffer(data, registry);
  factory GetEntitlementsResponse_Grant.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetEntitlementsResponse_Grant()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetEntitlementsResponse.Grant',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.entitlements.v1'),
      createEmptyInstance: GetEntitlementsResponse_Grant.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'purchaseId')
    ..aOS(2, _omitFieldNames ? '' : 'productId')
    ..aInt64(3, _omitFieldNames ? '' : 'paidAtMs')
    ..aInt64(4, _omitFieldNames ? '' : 'expiresAtMs')
    ..aOS(5, _omitFieldNames ? '' : 'bankId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetEntitlementsResponse_Grant clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetEntitlementsResponse_Grant copyWith(
          void Function(GetEntitlementsResponse_Grant) updates) =>
      super.copyWith(
              (message) => updates(message as GetEntitlementsResponse_Grant))
          as GetEntitlementsResponse_Grant;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetEntitlementsResponse_Grant() / GetEntitlementsResponse_Grant.new instead')
  static GetEntitlementsResponse_Grant create() =>
      GetEntitlementsResponse_Grant._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetEntitlementsResponse_Grant._();
  @$core.override
  GetEntitlementsResponse_Grant createEmptyInstance() =>
      GetEntitlementsResponse_Grant._();
  @$core.pragma('dart2js:noInline')
  static GetEntitlementsResponse_Grant getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetEntitlementsResponse_Grant>(
          GetEntitlementsResponse_Grant.$_createMessage);
  static GetEntitlementsResponse_Grant? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get purchaseId => $_getSZ(0);
  @$pb.TagNumber(1)
  set purchaseId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPurchaseId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPurchaseId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get productId => $_getSZ(1);
  @$pb.TagNumber(2)
  set productId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProductId() => $_has(1);
  @$pb.TagNumber(2)
  void clearProductId() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get paidAtMs => $_getI64(2);
  @$pb.TagNumber(3)
  set paidAtMs($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPaidAtMs() => $_has(2);
  @$pb.TagNumber(3)
  void clearPaidAtMs() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get expiresAtMs => $_getI64(3);
  @$pb.TagNumber(4)
  set expiresAtMs($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasExpiresAtMs() => $_has(3);
  @$pb.TagNumber(4)
  void clearExpiresAtMs() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get bankId => $_getSZ(4);
  @$pb.TagNumber(5)
  set bankId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBankId() => $_has(4);
  @$pb.TagNumber(5)
  void clearBankId() => $_clearField(5);
}

class GetEntitlementsResponse extends $pb.GeneratedMessage {
  factory GetEntitlementsResponse({
    $core.String? bankId,
    $core.Iterable<GetEntitlementsResponse_Grant>? grants,
  }) {
    final result = GetEntitlementsResponse._();
    if (bankId != null) result.bankId = bankId;
    if (grants != null) result.grants.addAll(grants);
    return result;
  }

  GetEntitlementsResponse._();

  factory GetEntitlementsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetEntitlementsResponse()..mergeFromBuffer(data, registry);
  factory GetEntitlementsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetEntitlementsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetEntitlementsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.entitlements.v1'),
      createEmptyInstance: GetEntitlementsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'bankId')
    ..pPM<GetEntitlementsResponse_Grant>(2, _omitFieldNames ? '' : 'grants',
        subBuilder: GetEntitlementsResponse_Grant.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetEntitlementsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetEntitlementsResponse copyWith(
          void Function(GetEntitlementsResponse) updates) =>
      super.copyWith((message) => updates(message as GetEntitlementsResponse))
          as GetEntitlementsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetEntitlementsResponse() / GetEntitlementsResponse.new instead')
  static GetEntitlementsResponse create() => GetEntitlementsResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetEntitlementsResponse._();
  @$core.override
  GetEntitlementsResponse createEmptyInstance() => GetEntitlementsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetEntitlementsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetEntitlementsResponse>(
          GetEntitlementsResponse.$_createMessage);
  static GetEntitlementsResponse? _defaultInstance;

  /// The requested bank, or empty when the request asked for every bank.
  @$pb.TagNumber(1)
  $core.String get bankId => $_getSZ(0);
  @$pb.TagNumber(1)
  set bankId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBankId() => $_has(0);
  @$pb.TagNumber(1)
  void clearBankId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<GetEntitlementsResponse_Grant> get grants => $_getList(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
