// This is a generated file - do not edit.
//
// Generated from repasar/api/services/sessions/v1/types.proto.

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

@$core.Deprecated('Use deviceKindDescriptor instead')
const DeviceKind$json = {
  '1': 'DeviceKind',
  '2': [
    {'1': 'DEVICE_KIND_UNSPECIFIED', '2': 0},
    {'1': 'DEVICE_KIND_PHONE', '2': 1},
    {'1': 'DEVICE_KIND_TABLET', '2': 2},
    {'1': 'DEVICE_KIND_LAPTOP', '2': 3},
    {'1': 'DEVICE_KIND_DESKTOP', '2': 4},
  ],
};

/// Descriptor for `DeviceKind`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List deviceKindDescriptor = $convert.base64Decode(
    'CgpEZXZpY2VLaW5kEhsKF0RFVklDRV9LSU5EX1VOU1BFQ0lGSUVEEAASFQoRREVWSUNFX0tJTk'
    'RfUEhPTkUQARIWChJERVZJQ0VfS0lORF9UQUJMRVQQAhIWChJERVZJQ0VfS0lORF9MQVBUT1AQ'
    'AxIXChNERVZJQ0VfS0lORF9ERVNLVE9QEAQ=');

@$core.Deprecated('Use sessionStatusDescriptor instead')
const SessionStatus$json = {
  '1': 'SessionStatus',
  '2': [
    {'1': 'SESSION_STATUS_UNSPECIFIED', '2': 0},
    {'1': 'SESSION_STATUS_ACTIVE', '2': 1},
    {'1': 'SESSION_STATUS_CLOSED', '2': 2},
    {'1': 'SESSION_STATUS_REVOKED', '2': 3},
    {'1': 'SESSION_STATUS_EXPIRED', '2': 4},
  ],
};

/// Descriptor for `SessionStatus`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List sessionStatusDescriptor = $convert.base64Decode(
    'Cg1TZXNzaW9uU3RhdHVzEh4KGlNFU1NJT05fU1RBVFVTX1VOU1BFQ0lGSUVEEAASGQoVU0VTU0'
    'lPTl9TVEFUVVNfQUNUSVZFEAESGQoVU0VTU0lPTl9TVEFUVVNfQ0xPU0VEEAISGgoWU0VTU0lP'
    'Tl9TVEFUVVNfUkVWT0tFRBADEhoKFlNFU1NJT05fU1RBVFVTX0VYUElSRUQQBA==');

@$core.Deprecated('Use deviceDescriptor instead')
const Device$json = {
  '1': 'Device',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'kind',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.repasar.api.services.sessions.v1.DeviceKind',
      '10': 'kind'
    },
    {'1': 'platform', '3': 4, '4': 1, '5': 9, '10': 'platform'},
  ],
};

/// Descriptor for `Device`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deviceDescriptor = $convert.base64Decode(
    'CgZEZXZpY2USEAoDa2V5GAEgASgJUgNrZXkSEgoEbmFtZRgCIAEoCVIEbmFtZRJACgRraW5kGA'
    'MgASgOMiwucmVwYXNhci5hcGkuc2VydmljZXMuc2Vzc2lvbnMudjEuRGV2aWNlS2luZFIEa2lu'
    'ZBIaCghwbGF0Zm9ybRgEIAEoCVIIcGxhdGZvcm0=');

@$core.Deprecated('Use sessionDescriptor instead')
const Session$json = {
  '1': 'Session',
  '2': [
    {'1': 'uid', '3': 1, '4': 1, '5': 9, '10': 'uid'},
    {'1': 'handle', '3': 2, '4': 1, '5': 9, '10': 'handle'},
    {'1': 'expires_at_ms', '3': 3, '4': 1, '5': 3, '10': 'expiresAtMs'},
    {'1': 'bank_id', '3': 4, '4': 1, '5': 9, '10': 'bankId'},
  ],
};

/// Descriptor for `Session`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sessionDescriptor = $convert.base64Decode(
    'CgdTZXNzaW9uEhAKA3VpZBgBIAEoCVIDdWlkEhYKBmhhbmRsZRgCIAEoCVIGaGFuZGxlEiIKDW'
    'V4cGlyZXNfYXRfbXMYAyABKANSC2V4cGlyZXNBdE1zEhcKB2JhbmtfaWQYBCABKAlSBmJhbmtJ'
    'ZA==');

@$core.Deprecated('Use deviceHistoryDescriptor instead')
const DeviceHistory$json = {
  '1': 'DeviceHistory',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'kind',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.repasar.api.services.sessions.v1.DeviceKind',
      '10': 'kind'
    },
    {'1': 'platform', '3': 3, '4': 1, '5': 9, '10': 'platform'},
    {'1': 'first_seen_at_ms', '3': 4, '4': 1, '5': 3, '10': 'firstSeenAtMs'},
    {'1': 'last_active_at_ms', '3': 5, '4': 1, '5': 3, '10': 'lastActiveAtMs'},
    {
      '1': 'status',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.repasar.api.services.sessions.v1.SessionStatus',
      '10': 'status'
    },
    {'1': 'current', '3': 7, '4': 1, '5': 8, '10': 'current'},
    {'1': 'handle', '3': 8, '4': 1, '5': 9, '10': 'handle'},
  ],
};

/// Descriptor for `DeviceHistory`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deviceHistoryDescriptor = $convert.base64Decode(
    'Cg1EZXZpY2VIaXN0b3J5EhIKBG5hbWUYASABKAlSBG5hbWUSQAoEa2luZBgCIAEoDjIsLnJlcG'
    'FzYXIuYXBpLnNlcnZpY2VzLnNlc3Npb25zLnYxLkRldmljZUtpbmRSBGtpbmQSGgoIcGxhdGZv'
    'cm0YAyABKAlSCHBsYXRmb3JtEicKEGZpcnN0X3NlZW5fYXRfbXMYBCABKANSDWZpcnN0U2Vlbk'
    'F0TXMSKQoRbGFzdF9hY3RpdmVfYXRfbXMYBSABKANSDmxhc3RBY3RpdmVBdE1zEkcKBnN0YXR1'
    'cxgGIAEoDjIvLnJlcGFzYXIuYXBpLnNlcnZpY2VzLnNlc3Npb25zLnYxLlNlc3Npb25TdGF0dX'
    'NSBnN0YXR1cxIYCgdjdXJyZW50GAcgASgIUgdjdXJyZW50EhYKBmhhbmRsZRgIIAEoCVIGaGFu'
    'ZGxl');

@$core.Deprecated('Use replacementDescriptor instead')
const Replacement$json = {
  '1': 'Replacement',
  '2': [
    {'1': 'label', '3': 1, '4': 1, '5': 9, '10': 'label'},
    {'1': 'last_active_at_ms', '3': 2, '4': 1, '5': 3, '10': 'lastActiveAtMs'},
    {'1': 'challenge', '3': 3, '4': 1, '5': 9, '10': 'challenge'},
  ],
};

/// Descriptor for `Replacement`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List replacementDescriptor = $convert.base64Decode(
    'CgtSZXBsYWNlbWVudBIUCgVsYWJlbBgBIAEoCVIFbGFiZWwSKQoRbGFzdF9hY3RpdmVfYXRfbX'
    'MYAiABKANSDmxhc3RBY3RpdmVBdE1zEhwKCWNoYWxsZW5nZRgDIAEoCVIJY2hhbGxlbmdl');

@$core.Deprecated('Use sessionLimitDescriptor instead')
const SessionLimit$json = {
  '1': 'SessionLimit',
  '2': [
    {
      '1': 'choices',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.repasar.api.services.sessions.v1.Replacement',
      '10': 'choices'
    },
  ],
};

/// Descriptor for `SessionLimit`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sessionLimitDescriptor = $convert.base64Decode(
    'CgxTZXNzaW9uTGltaXQSRwoHY2hvaWNlcxgBIAMoCzItLnJlcGFzYXIuYXBpLnNlcnZpY2VzLn'
    'Nlc3Npb25zLnYxLlJlcGxhY2VtZW50UgdjaG9pY2Vz');
