// This is a generated file - do not edit.
//
// Generated from repasar/api/services/entitlements/v1/service.proto.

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

import 'get_entitlements.pbjson.dart' as $0;

const $core.Map<$core.String, $core.dynamic> EntitlementsServiceBase$json = {
  '1': 'EntitlementsService',
  '2': [
    {
      '1': 'GetEntitlements',
      '2': '.repasar.api.services.entitlements.v1.GetEntitlementsRequest',
      '3': '.repasar.api.services.entitlements.v1.GetEntitlementsResponse'
    },
  ],
};

@$core.Deprecated('Use entitlementsServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    EntitlementsServiceBase$messageJson = {
  '.repasar.api.services.entitlements.v1.GetEntitlementsRequest':
      $0.GetEntitlementsRequest$json,
  '.repasar.api.services.entitlements.v1.GetEntitlementsResponse':
      $0.GetEntitlementsResponse$json,
  '.repasar.api.services.entitlements.v1.GetEntitlementsResponse.Grant':
      $0.GetEntitlementsResponse_Grant$json,
};

/// Descriptor for `EntitlementsService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List entitlementsServiceDescriptor = $convert.base64Decode(
    'ChNFbnRpdGxlbWVudHNTZXJ2aWNlEo4BCg9HZXRFbnRpdGxlbWVudHMSPC5yZXBhc2FyLmFwaS'
    '5zZXJ2aWNlcy5lbnRpdGxlbWVudHMudjEuR2V0RW50aXRsZW1lbnRzUmVxdWVzdBo9LnJlcGFz'
    'YXIuYXBpLnNlcnZpY2VzLmVudGl0bGVtZW50cy52MS5HZXRFbnRpdGxlbWVudHNSZXNwb25zZQ'
    '==');
