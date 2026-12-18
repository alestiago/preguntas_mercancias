// This is a generated file - do not edit.
//
// Generated from repasar/api/services/accounts/v1/service.proto.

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

import 'delete_account.pbjson.dart' as $0;
import 'transfer_purchase.pbjson.dart' as $1;

const $core.Map<$core.String, $core.dynamic> AccountsServiceBase$json = {
  '1': 'AccountsService',
  '2': [
    {
      '1': 'DeleteAccount',
      '2': '.repasar.api.services.accounts.v1.DeleteAccountRequest',
      '3': '.repasar.api.services.accounts.v1.DeleteAccountResponse'
    },
    {
      '1': 'TransferPurchase',
      '2': '.repasar.api.services.accounts.v1.TransferPurchaseRequest',
      '3': '.repasar.api.services.accounts.v1.TransferPurchaseResponse'
    },
  ],
};

@$core.Deprecated('Use accountsServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    AccountsServiceBase$messageJson = {
  '.repasar.api.services.accounts.v1.DeleteAccountRequest':
      $0.DeleteAccountRequest$json,
  '.repasar.api.services.accounts.v1.DeleteAccountResponse':
      $0.DeleteAccountResponse$json,
  '.repasar.api.services.accounts.v1.TransferPurchaseRequest':
      $1.TransferPurchaseRequest$json,
  '.repasar.api.services.accounts.v1.TransferPurchaseResponse':
      $1.TransferPurchaseResponse$json,
};

/// Descriptor for `AccountsService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List accountsServiceDescriptor = $convert.base64Decode(
    'Cg9BY2NvdW50c1NlcnZpY2USgAEKDURlbGV0ZUFjY291bnQSNi5yZXBhc2FyLmFwaS5zZXJ2aW'
    'Nlcy5hY2NvdW50cy52MS5EZWxldGVBY2NvdW50UmVxdWVzdBo3LnJlcGFzYXIuYXBpLnNlcnZp'
    'Y2VzLmFjY291bnRzLnYxLkRlbGV0ZUFjY291bnRSZXNwb25zZRKJAQoQVHJhbnNmZXJQdXJjaG'
    'FzZRI5LnJlcGFzYXIuYXBpLnNlcnZpY2VzLmFjY291bnRzLnYxLlRyYW5zZmVyUHVyY2hhc2VS'
    'ZXF1ZXN0GjoucmVwYXNhci5hcGkuc2VydmljZXMuYWNjb3VudHMudjEuVHJhbnNmZXJQdXJjaG'
    'FzZVJlc3BvbnNl');
