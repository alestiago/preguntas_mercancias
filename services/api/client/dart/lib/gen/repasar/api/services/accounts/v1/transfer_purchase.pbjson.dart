// This is a generated file - do not edit.
//
// Generated from repasar/api/services/accounts/v1/transfer_purchase.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use transferPurchaseRequestDescriptor instead')
const TransferPurchaseRequest$json = {
  '1': 'TransferPurchaseRequest',
  '2': [
    {'1': 'purchase_id', '3': 1, '4': 1, '5': 9, '10': 'purchaseId'},
    {'1': 'consent', '3': 2, '4': 1, '5': 8, '10': 'consent'},
  ],
};

/// Descriptor for `TransferPurchaseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transferPurchaseRequestDescriptor =
    $convert.base64Decode(
        'ChdUcmFuc2ZlclB1cmNoYXNlUmVxdWVzdBIfCgtwdXJjaGFzZV9pZBgBIAEoCVIKcHVyY2hhc2'
        'VJZBIYCgdjb25zZW50GAIgASgIUgdjb25zZW50');

@$core.Deprecated('Use transferPurchaseResponseDescriptor instead')
const TransferPurchaseResponse$json = {
  '1': 'TransferPurchaseResponse',
  '2': [
    {'1': 'requires_review', '3': 1, '4': 1, '5': 8, '10': 'requiresReview'},
  ],
};

/// Descriptor for `TransferPurchaseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transferPurchaseResponseDescriptor =
    $convert.base64Decode(
        'ChhUcmFuc2ZlclB1cmNoYXNlUmVzcG9uc2USJwoPcmVxdWlyZXNfcmV2aWV3GAEgASgIUg5yZX'
        'F1aXJlc1Jldmlldw==');
