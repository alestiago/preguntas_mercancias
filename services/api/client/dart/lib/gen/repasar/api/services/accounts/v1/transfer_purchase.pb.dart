// This is a generated file - do not edit.
//
// Generated from repasar/api/services/accounts/v1/transfer_purchase.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class TransferPurchaseRequest extends $pb.GeneratedMessage {
  factory TransferPurchaseRequest({
    $core.String? purchaseId,
    $core.bool? consent,
  }) {
    final result = TransferPurchaseRequest._();
    if (purchaseId != null) result.purchaseId = purchaseId;
    if (consent != null) result.consent = consent;
    return result;
  }

  TransferPurchaseRequest._();

  factory TransferPurchaseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransferPurchaseRequest()..mergeFromBuffer(data, registry);
  factory TransferPurchaseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransferPurchaseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TransferPurchaseRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.accounts.v1'),
      createEmptyInstance: TransferPurchaseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'purchaseId')
    ..aOB(2, _omitFieldNames ? '' : 'consent')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransferPurchaseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransferPurchaseRequest copyWith(
          void Function(TransferPurchaseRequest) updates) =>
      super.copyWith((message) => updates(message as TransferPurchaseRequest))
          as TransferPurchaseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TransferPurchaseRequest() / TransferPurchaseRequest.new instead')
  static TransferPurchaseRequest create() => TransferPurchaseRequest._();
  static $pb.GeneratedMessage $_createMessage() => TransferPurchaseRequest._();
  @$core.override
  TransferPurchaseRequest createEmptyInstance() => TransferPurchaseRequest._();
  @$core.pragma('dart2js:noInline')
  static TransferPurchaseRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TransferPurchaseRequest>(
          TransferPurchaseRequest.$_createMessage);
  static TransferPurchaseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get purchaseId => $_getSZ(0);
  @$pb.TagNumber(1)
  set purchaseId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPurchaseId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPurchaseId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get consent => $_getBF(1);
  @$pb.TagNumber(2)
  set consent($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasConsent() => $_has(1);
  @$pb.TagNumber(2)
  void clearConsent() => $_clearField(2);
}

class TransferPurchaseResponse extends $pb.GeneratedMessage {
  factory TransferPurchaseResponse({
    $core.bool? requiresReview,
  }) {
    final result = TransferPurchaseResponse._();
    if (requiresReview != null) result.requiresReview = requiresReview;
    return result;
  }

  TransferPurchaseResponse._();

  factory TransferPurchaseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransferPurchaseResponse()..mergeFromBuffer(data, registry);
  factory TransferPurchaseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransferPurchaseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TransferPurchaseResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.accounts.v1'),
      createEmptyInstance: TransferPurchaseResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'requiresReview')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransferPurchaseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransferPurchaseResponse copyWith(
          void Function(TransferPurchaseResponse) updates) =>
      super.copyWith((message) => updates(message as TransferPurchaseResponse))
          as TransferPurchaseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TransferPurchaseResponse() / TransferPurchaseResponse.new instead')
  static TransferPurchaseResponse create() => TransferPurchaseResponse._();
  static $pb.GeneratedMessage $_createMessage() => TransferPurchaseResponse._();
  @$core.override
  TransferPurchaseResponse createEmptyInstance() =>
      TransferPurchaseResponse._();
  @$core.pragma('dart2js:noInline')
  static TransferPurchaseResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TransferPurchaseResponse>(
          TransferPurchaseResponse.$_createMessage);
  static TransferPurchaseResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get requiresReview => $_getBF(0);
  @$pb.TagNumber(1)
  set requiresReview($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequiresReview() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequiresReview() => $_clearField(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
