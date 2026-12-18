// This is a generated file - do not edit.
//
// Generated from repasar/api/services/entitlements/v1/get_entitlements.proto.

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

@$core.Deprecated('Use getEntitlementsRequestDescriptor instead')
const GetEntitlementsRequest$json = {
  '1': 'GetEntitlementsRequest',
  '2': [
    {'1': 'bank_id', '3': 1, '4': 1, '5': 9, '10': 'bankId'},
  ],
};

/// Descriptor for `GetEntitlementsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getEntitlementsRequestDescriptor =
    $convert.base64Decode(
        'ChZHZXRFbnRpdGxlbWVudHNSZXF1ZXN0EhcKB2JhbmtfaWQYASABKAlSBmJhbmtJZA==');

@$core.Deprecated('Use getEntitlementsResponseDescriptor instead')
const GetEntitlementsResponse$json = {
  '1': 'GetEntitlementsResponse',
  '2': [
    {'1': 'bank_id', '3': 1, '4': 1, '5': 9, '10': 'bankId'},
    {
      '1': 'grants',
      '3': 2,
      '4': 3,
      '5': 11,
      '6':
          '.repasar.api.services.entitlements.v1.GetEntitlementsResponse.Grant',
      '10': 'grants'
    },
  ],
  '3': [GetEntitlementsResponse_Grant$json],
};

@$core.Deprecated('Use getEntitlementsResponseDescriptor instead')
const GetEntitlementsResponse_Grant$json = {
  '1': 'Grant',
  '2': [
    {'1': 'purchase_id', '3': 1, '4': 1, '5': 9, '10': 'purchaseId'},
    {'1': 'product_id', '3': 2, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'paid_at_ms', '3': 3, '4': 1, '5': 3, '10': 'paidAtMs'},
    {'1': 'expires_at_ms', '3': 4, '4': 1, '5': 3, '10': 'expiresAtMs'},
    {'1': 'bank_id', '3': 5, '4': 1, '5': 9, '10': 'bankId'},
  ],
};

/// Descriptor for `GetEntitlementsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getEntitlementsResponseDescriptor = $convert.base64Decode(
    'ChdHZXRFbnRpdGxlbWVudHNSZXNwb25zZRIXCgdiYW5rX2lkGAEgASgJUgZiYW5rSWQSWwoGZ3'
    'JhbnRzGAIgAygLMkMucmVwYXNhci5hcGkuc2VydmljZXMuZW50aXRsZW1lbnRzLnYxLkdldEVu'
    'dGl0bGVtZW50c1Jlc3BvbnNlLkdyYW50UgZncmFudHMaogEKBUdyYW50Eh8KC3B1cmNoYXNlX2'
    'lkGAEgASgJUgpwdXJjaGFzZUlkEh0KCnByb2R1Y3RfaWQYAiABKAlSCXByb2R1Y3RJZBIcCgpw'
    'YWlkX2F0X21zGAMgASgDUghwYWlkQXRNcxIiCg1leHBpcmVzX2F0X21zGAQgASgDUgtleHBpcm'
    'VzQXRNcxIXCgdiYW5rX2lkGAUgASgJUgZiYW5rSWQ=');
