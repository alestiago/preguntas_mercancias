// This is a generated file - do not edit.
//
// Generated from repasar/api/services/billing/v1/create_checkout.proto.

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

@$core.Deprecated('Use createCheckoutRequestDescriptor instead')
const CreateCheckoutRequest$json = {
  '1': 'CreateCheckoutRequest',
  '2': [
    {'1': 'bank_id', '3': 1, '4': 1, '5': 9, '10': 'bankId'},
    {'1': 'product_id', '3': 2, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'request_id', '3': 3, '4': 1, '5': 9, '10': 'requestId'},
  ],
};

/// Descriptor for `CreateCheckoutRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createCheckoutRequestDescriptor = $convert.base64Decode(
    'ChVDcmVhdGVDaGVja291dFJlcXVlc3QSFwoHYmFua19pZBgBIAEoCVIGYmFua0lkEh0KCnByb2'
    'R1Y3RfaWQYAiABKAlSCXByb2R1Y3RJZBIdCgpyZXF1ZXN0X2lkGAMgASgJUglyZXF1ZXN0SWQ=');

@$core.Deprecated('Use createCheckoutResponseDescriptor instead')
const CreateCheckoutResponse$json = {
  '1': 'CreateCheckoutResponse',
  '2': [
    {'1': 'order_id', '3': 1, '4': 1, '5': 9, '10': 'orderId'},
    {'1': 'checkout_url', '3': 2, '4': 1, '5': 9, '10': 'checkoutUrl'},
  ],
};

/// Descriptor for `CreateCheckoutResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createCheckoutResponseDescriptor =
    $convert.base64Decode(
        'ChZDcmVhdGVDaGVja291dFJlc3BvbnNlEhkKCG9yZGVyX2lkGAEgASgJUgdvcmRlcklkEiEKDG'
        'NoZWNrb3V0X3VybBgCIAEoCVILY2hlY2tvdXRVcmw=');
