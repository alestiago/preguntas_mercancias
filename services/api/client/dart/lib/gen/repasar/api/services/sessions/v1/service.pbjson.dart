// This is a generated file - do not edit.
//
// Generated from repasar/api/services/sessions/v1/service.proto.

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

import 'current.pbjson.dart' as $2;
import 'list.pbjson.dart' as $3;
import 'open.pbjson.dart' as $0;
import 'record_activity.pbjson.dart' as $5;
import 'replace.pbjson.dart' as $1;
import 'revoke.pbjson.dart' as $4;
import 'types.pbjson.dart' as $6;

const $core.Map<$core.String, $core.dynamic> SessionsServiceBase$json = {
  '1': 'SessionsService',
  '2': [
    {
      '1': 'Open',
      '2': '.repasar.api.services.sessions.v1.OpenRequest',
      '3': '.repasar.api.services.sessions.v1.OpenResponse'
    },
    {
      '1': 'Replace',
      '2': '.repasar.api.services.sessions.v1.ReplaceRequest',
      '3': '.repasar.api.services.sessions.v1.ReplaceResponse'
    },
    {
      '1': 'Current',
      '2': '.repasar.api.services.sessions.v1.CurrentRequest',
      '3': '.repasar.api.services.sessions.v1.CurrentResponse'
    },
    {
      '1': 'List',
      '2': '.repasar.api.services.sessions.v1.ListRequest',
      '3': '.repasar.api.services.sessions.v1.ListResponse'
    },
    {
      '1': 'Revoke',
      '2': '.repasar.api.services.sessions.v1.RevokeRequest',
      '3': '.repasar.api.services.sessions.v1.RevokeResponse'
    },
    {
      '1': 'RecordActivity',
      '2': '.repasar.api.services.sessions.v1.RecordActivityRequest',
      '3': '.repasar.api.services.sessions.v1.RecordActivityResponse'
    },
  ],
};

@$core.Deprecated('Use sessionsServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    SessionsServiceBase$messageJson = {
  '.repasar.api.services.sessions.v1.OpenRequest': $0.OpenRequest$json,
  '.repasar.api.services.sessions.v1.Device': $6.Device$json,
  '.repasar.api.services.sessions.v1.OpenResponse': $0.OpenResponse$json,
  '.repasar.api.services.sessions.v1.Session': $6.Session$json,
  '.repasar.api.services.sessions.v1.SessionLimit': $6.SessionLimit$json,
  '.repasar.api.services.sessions.v1.Replacement': $6.Replacement$json,
  '.repasar.api.services.sessions.v1.ReplaceRequest': $1.ReplaceRequest$json,
  '.repasar.api.services.sessions.v1.ReplaceResponse': $1.ReplaceResponse$json,
  '.repasar.api.services.sessions.v1.CurrentRequest': $2.CurrentRequest$json,
  '.repasar.api.services.sessions.v1.CurrentResponse': $2.CurrentResponse$json,
  '.repasar.api.services.sessions.v1.ListRequest': $3.ListRequest$json,
  '.repasar.api.services.sessions.v1.ListResponse': $3.ListResponse$json,
  '.repasar.api.services.sessions.v1.DeviceHistory': $6.DeviceHistory$json,
  '.repasar.api.services.sessions.v1.RevokeRequest': $4.RevokeRequest$json,
  '.repasar.api.services.sessions.v1.RevokeResponse': $4.RevokeResponse$json,
  '.repasar.api.services.sessions.v1.RecordActivityRequest':
      $5.RecordActivityRequest$json,
  '.repasar.api.services.sessions.v1.RecordActivityResponse':
      $5.RecordActivityResponse$json,
};

/// Descriptor for `SessionsService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List sessionsServiceDescriptor = $convert.base64Decode(
    'Cg9TZXNzaW9uc1NlcnZpY2USZQoET3BlbhItLnJlcGFzYXIuYXBpLnNlcnZpY2VzLnNlc3Npb2'
    '5zLnYxLk9wZW5SZXF1ZXN0Gi4ucmVwYXNhci5hcGkuc2VydmljZXMuc2Vzc2lvbnMudjEuT3Bl'
    'blJlc3BvbnNlEm4KB1JlcGxhY2USMC5yZXBhc2FyLmFwaS5zZXJ2aWNlcy5zZXNzaW9ucy52MS'
    '5SZXBsYWNlUmVxdWVzdBoxLnJlcGFzYXIuYXBpLnNlcnZpY2VzLnNlc3Npb25zLnYxLlJlcGxh'
    'Y2VSZXNwb25zZRJuCgdDdXJyZW50EjAucmVwYXNhci5hcGkuc2VydmljZXMuc2Vzc2lvbnMudj'
    'EuQ3VycmVudFJlcXVlc3QaMS5yZXBhc2FyLmFwaS5zZXJ2aWNlcy5zZXNzaW9ucy52MS5DdXJy'
    'ZW50UmVzcG9uc2USZQoETGlzdBItLnJlcGFzYXIuYXBpLnNlcnZpY2VzLnNlc3Npb25zLnYxLk'
    'xpc3RSZXF1ZXN0Gi4ucmVwYXNhci5hcGkuc2VydmljZXMuc2Vzc2lvbnMudjEuTGlzdFJlc3Bv'
    'bnNlEmsKBlJldm9rZRIvLnJlcGFzYXIuYXBpLnNlcnZpY2VzLnNlc3Npb25zLnYxLlJldm9rZV'
    'JlcXVlc3QaMC5yZXBhc2FyLmFwaS5zZXJ2aWNlcy5zZXNzaW9ucy52MS5SZXZva2VSZXNwb25z'
    'ZRKDAQoOUmVjb3JkQWN0aXZpdHkSNy5yZXBhc2FyLmFwaS5zZXJ2aWNlcy5zZXNzaW9ucy52MS'
    '5SZWNvcmRBY3Rpdml0eVJlcXVlc3QaOC5yZXBhc2FyLmFwaS5zZXJ2aWNlcy5zZXNzaW9ucy52'
    'MS5SZWNvcmRBY3Rpdml0eVJlc3BvbnNl');
