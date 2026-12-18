// This is a generated file - do not edit.
//
// Generated from repasar/api/services/billing/v1/get_offer.proto.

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

@$core.Deprecated('Use getOfferRequestDescriptor instead')
const GetOfferRequest$json = {
  '1': 'GetOfferRequest',
  '2': [
    {'1': 'bank_id', '3': 1, '4': 1, '5': 9, '10': 'bankId'},
    {'1': 'product_id', '3': 2, '4': 1, '5': 9, '10': 'productId'},
  ],
};

/// Descriptor for `GetOfferRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getOfferRequestDescriptor = $convert.base64Decode(
    'Cg9HZXRPZmZlclJlcXVlc3QSFwoHYmFua19pZBgBIAEoCVIGYmFua0lkEh0KCnByb2R1Y3RfaW'
    'QYAiABKAlSCXByb2R1Y3RJZA==');

@$core.Deprecated('Use getOfferResponseDescriptor instead')
const GetOfferResponse$json = {
  '1': 'GetOfferResponse',
  '2': [
    {'1': 'bank_id', '3': 1, '4': 1, '5': 9, '10': 'bankId'},
    {'1': 'product_id', '3': 2, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'amount_minor', '3': 3, '4': 1, '5': 13, '10': 'amountMinor'},
    {'1': 'currency', '3': 4, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'duration_days', '3': 5, '4': 1, '5': 13, '10': 'durationDays'},
  ],
};

/// Descriptor for `GetOfferResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getOfferResponseDescriptor = $convert.base64Decode(
    'ChBHZXRPZmZlclJlc3BvbnNlEhcKB2JhbmtfaWQYASABKAlSBmJhbmtJZBIdCgpwcm9kdWN0X2'
    'lkGAIgASgJUglwcm9kdWN0SWQSIQoMYW1vdW50X21pbm9yGAMgASgNUgthbW91bnRNaW5vchIa'
    'CghjdXJyZW5jeRgEIAEoCVIIY3VycmVuY3kSIwoNZHVyYXRpb25fZGF5cxgFIAEoDVIMZHVyYX'
    'Rpb25EYXlz');
