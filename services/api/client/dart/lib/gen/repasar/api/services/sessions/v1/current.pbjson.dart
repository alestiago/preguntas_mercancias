// This is a generated file - do not edit.
//
// Generated from repasar/api/services/sessions/v1/current.proto.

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

@$core.Deprecated('Use currentRequestDescriptor instead')
const CurrentRequest$json = {
  '1': 'CurrentRequest',
};

/// Descriptor for `CurrentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List currentRequestDescriptor =
    $convert.base64Decode('Cg5DdXJyZW50UmVxdWVzdA==');

@$core.Deprecated('Use currentResponseDescriptor instead')
const CurrentResponse$json = {
  '1': 'CurrentResponse',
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

/// Descriptor for `CurrentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List currentResponseDescriptor = $convert.base64Decode(
    'Cg9DdXJyZW50UmVzcG9uc2USQwoHc2Vzc2lvbhgBIAEoCzIpLnJlcGFzYXIuYXBpLnNlcnZpY2'
    'VzLnNlc3Npb25zLnYxLlNlc3Npb25SB3Nlc3Npb24=');
