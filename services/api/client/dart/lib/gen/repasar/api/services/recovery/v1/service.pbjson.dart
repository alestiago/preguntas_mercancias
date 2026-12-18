// This is a generated file - do not edit.
//
// Generated from repasar/api/services/recovery/v1/service.proto.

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

import 'confirm_recovery.pbjson.dart' as $1;
import 'start_recovery.pbjson.dart' as $0;

const $core.Map<$core.String, $core.dynamic> RecoveryServiceBase$json = {
  '1': 'RecoveryService',
  '2': [
    {
      '1': 'StartRecovery',
      '2': '.repasar.api.services.recovery.v1.StartRecoveryRequest',
      '3': '.repasar.api.services.recovery.v1.StartRecoveryResponse'
    },
    {
      '1': 'ConfirmRecovery',
      '2': '.repasar.api.services.recovery.v1.ConfirmRecoveryRequest',
      '3': '.repasar.api.services.recovery.v1.ConfirmRecoveryResponse'
    },
  ],
};

@$core.Deprecated('Use recoveryServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    RecoveryServiceBase$messageJson = {
  '.repasar.api.services.recovery.v1.StartRecoveryRequest':
      $0.StartRecoveryRequest$json,
  '.repasar.api.services.recovery.v1.StartRecoveryResponse':
      $0.StartRecoveryResponse$json,
  '.repasar.api.services.recovery.v1.ConfirmRecoveryRequest':
      $1.ConfirmRecoveryRequest$json,
  '.repasar.api.services.recovery.v1.ConfirmRecoveryResponse':
      $1.ConfirmRecoveryResponse$json,
};

/// Descriptor for `RecoveryService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List recoveryServiceDescriptor = $convert.base64Decode(
    'Cg9SZWNvdmVyeVNlcnZpY2USgAEKDVN0YXJ0UmVjb3ZlcnkSNi5yZXBhc2FyLmFwaS5zZXJ2aW'
    'Nlcy5yZWNvdmVyeS52MS5TdGFydFJlY292ZXJ5UmVxdWVzdBo3LnJlcGFzYXIuYXBpLnNlcnZp'
    'Y2VzLnJlY292ZXJ5LnYxLlN0YXJ0UmVjb3ZlcnlSZXNwb25zZRKGAQoPQ29uZmlybVJlY292ZX'
    'J5EjgucmVwYXNhci5hcGkuc2VydmljZXMucmVjb3ZlcnkudjEuQ29uZmlybVJlY292ZXJ5UmVx'
    'dWVzdBo5LnJlcGFzYXIuYXBpLnNlcnZpY2VzLnJlY292ZXJ5LnYxLkNvbmZpcm1SZWNvdmVyeV'
    'Jlc3BvbnNl');
