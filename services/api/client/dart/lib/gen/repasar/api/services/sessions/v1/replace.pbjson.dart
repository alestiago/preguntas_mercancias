// This is a generated file - do not edit.
//
// Generated from repasar/api/services/sessions/v1/replace.proto.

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

@$core.Deprecated('Use replaceRequestDescriptor instead')
const ReplaceRequest$json = {
  '1': 'ReplaceRequest',
  '2': [
    {
      '1': 'device',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.repasar.api.services.sessions.v1.Device',
      '10': 'device'
    },
    {'1': 'challenge', '3': 2, '4': 1, '5': 9, '10': 'challenge'},
    {'1': 'bank_id', '3': 3, '4': 1, '5': 9, '10': 'bankId'},
  ],
};

/// Descriptor for `ReplaceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List replaceRequestDescriptor = $convert.base64Decode(
    'Cg5SZXBsYWNlUmVxdWVzdBJACgZkZXZpY2UYASABKAsyKC5yZXBhc2FyLmFwaS5zZXJ2aWNlcy'
    '5zZXNzaW9ucy52MS5EZXZpY2VSBmRldmljZRIcCgljaGFsbGVuZ2UYAiABKAlSCWNoYWxsZW5n'
    'ZRIXCgdiYW5rX2lkGAMgASgJUgZiYW5rSWQ=');

@$core.Deprecated('Use replaceResponseDescriptor instead')
const ReplaceResponse$json = {
  '1': 'ReplaceResponse',
  '2': [
    {
      '1': 'session',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.repasar.api.services.sessions.v1.Session',
      '10': 'session'
    },
  ],
};

/// Descriptor for `ReplaceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List replaceResponseDescriptor = $convert.base64Decode(
    'Cg9SZXBsYWNlUmVzcG9uc2USQwoHc2Vzc2lvbhgBIAEoCzIpLnJlcGFzYXIuYXBpLnNlcnZpY2'
    'VzLnNlc3Npb25zLnYxLlNlc3Npb25SB3Nlc3Npb24=');
