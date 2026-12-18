// This is a generated file - do not edit.
//
// Generated from repasar/api/services/recovery/v1/confirm_recovery.proto.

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

@$core.Deprecated('Use confirmRecoveryRequestDescriptor instead')
const ConfirmRecoveryRequest$json = {
  '1': 'ConfirmRecoveryRequest',
  '2': [
    {'1': 'request_id', '3': 1, '4': 1, '5': 9, '10': 'requestId'},
    {'1': 'code', '3': 2, '4': 1, '5': 9, '10': 'code'},
    {'1': 'confirm', '3': 3, '4': 1, '5': 8, '10': 'confirm'},
  ],
};

/// Descriptor for `ConfirmRecoveryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmRecoveryRequestDescriptor =
    $convert.base64Decode(
        'ChZDb25maXJtUmVjb3ZlcnlSZXF1ZXN0Eh0KCnJlcXVlc3RfaWQYASABKAlSCXJlcXVlc3RJZB'
        'ISCgRjb2RlGAIgASgJUgRjb2RlEhgKB2NvbmZpcm0YAyABKAhSB2NvbmZpcm0=');

@$core.Deprecated('Use confirmRecoveryResponseDescriptor instead')
const ConfirmRecoveryResponse$json = {
  '1': 'ConfirmRecoveryResponse',
  '2': [
    {'1': 'requires_review', '3': 1, '4': 1, '5': 8, '10': 'requiresReview'},
  ],
};

/// Descriptor for `ConfirmRecoveryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmRecoveryResponseDescriptor =
    $convert.base64Decode(
        'ChdDb25maXJtUmVjb3ZlcnlSZXNwb25zZRInCg9yZXF1aXJlc19yZXZpZXcYASABKAhSDnJlcX'
        'VpcmVzUmV2aWV3');
