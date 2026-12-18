// This is a generated file - do not edit.
//
// Generated from repasar/api/services/sessions/v1/open.proto.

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

@$core.Deprecated('Use openRequestDescriptor instead')
const OpenRequest$json = {
  '1': 'OpenRequest',
  '2': [
    {
      '1': 'device',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.repasar.api.services.sessions.v1.Device',
      '10': 'device'
    },
    {'1': 'bank_id', '3': 2, '4': 1, '5': 9, '10': 'bankId'},
  ],
};

/// Descriptor for `OpenRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openRequestDescriptor = $convert.base64Decode(
    'CgtPcGVuUmVxdWVzdBJACgZkZXZpY2UYASABKAsyKC5yZXBhc2FyLmFwaS5zZXJ2aWNlcy5zZX'
    'NzaW9ucy52MS5EZXZpY2VSBmRldmljZRIXCgdiYW5rX2lkGAIgASgJUgZiYW5rSWQ=');

@$core.Deprecated('Use openResponseDescriptor instead')
const OpenResponse$json = {
  '1': 'OpenResponse',
  '2': [
    {
      '1': 'session',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.repasar.api.services.sessions.v1.Session',
      '9': 0,
      '10': 'session'
    },
    {
      '1': 'limit',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.repasar.api.services.sessions.v1.SessionLimit',
      '9': 0,
      '10': 'limit'
    },
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `OpenResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openResponseDescriptor = $convert.base64Decode(
    'CgxPcGVuUmVzcG9uc2USRQoHc2Vzc2lvbhgBIAEoCzIpLnJlcGFzYXIuYXBpLnNlcnZpY2VzLn'
    'Nlc3Npb25zLnYxLlNlc3Npb25IAFIHc2Vzc2lvbhJGCgVsaW1pdBgCIAEoCzIuLnJlcGFzYXIu'
    'YXBpLnNlcnZpY2VzLnNlc3Npb25zLnYxLlNlc3Npb25MaW1pdEgAUgVsaW1pdEIICgZyZXN1bH'
    'Q=');
