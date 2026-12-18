// This is a generated file - do not edit.
//
// Generated from repasar/api/services/recovery/v1/start_recovery.proto.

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

@$core.Deprecated('Use startRecoveryRequestDescriptor instead')
const StartRecoveryRequest$json = {
  '1': 'StartRecoveryRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'bank_id', '3': 2, '4': 1, '5': 9, '10': 'bankId'},
  ],
};

/// Descriptor for `StartRecoveryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startRecoveryRequestDescriptor = $convert.base64Decode(
    'ChRTdGFydFJlY292ZXJ5UmVxdWVzdBIUCgVlbWFpbBgBIAEoCVIFZW1haWwSFwoHYmFua19pZB'
    'gCIAEoCVIGYmFua0lk');

@$core.Deprecated('Use startRecoveryResponseDescriptor instead')
const StartRecoveryResponse$json = {
  '1': 'StartRecoveryResponse',
  '2': [
    {'1': 'request_id', '3': 1, '4': 1, '5': 9, '10': 'requestId'},
  ],
};

/// Descriptor for `StartRecoveryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startRecoveryResponseDescriptor = $convert.base64Decode(
    'ChVTdGFydFJlY292ZXJ5UmVzcG9uc2USHQoKcmVxdWVzdF9pZBgBIAEoCVIJcmVxdWVzdElk');
