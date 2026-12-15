// This is a generated file - do not edit.
//
// Generated from repasar/api/services/billing/v1/service.proto.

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

import 'create_checkout.pbjson.dart' as $1;
import 'get_offer.pbjson.dart' as $0;

const $core.Map<$core.String, $core.dynamic> BillingServiceBase$json = {
  '1': 'BillingService',
  '2': [
    {
      '1': 'GetOffer',
      '2': '.repasar.api.services.billing.v1.GetOfferRequest',
      '3': '.repasar.api.services.billing.v1.GetOfferResponse'
    },
    {
      '1': 'CreateCheckout',
      '2': '.repasar.api.services.billing.v1.CreateCheckoutRequest',
      '3': '.repasar.api.services.billing.v1.CreateCheckoutResponse'
    },
  ],
};

@$core.Deprecated('Use billingServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    BillingServiceBase$messageJson = {
  '.repasar.api.services.billing.v1.GetOfferRequest': $0.GetOfferRequest$json,
  '.repasar.api.services.billing.v1.GetOfferResponse': $0.GetOfferResponse$json,
  '.repasar.api.services.billing.v1.CreateCheckoutRequest':
      $1.CreateCheckoutRequest$json,
  '.repasar.api.services.billing.v1.CreateCheckoutResponse':
      $1.CreateCheckoutResponse$json,
};

/// Descriptor for `BillingService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List billingServiceDescriptor = $convert.base64Decode(
    'Cg5CaWxsaW5nU2VydmljZRJvCghHZXRPZmZlchIwLnJlcGFzYXIuYXBpLnNlcnZpY2VzLmJpbG'
    'xpbmcudjEuR2V0T2ZmZXJSZXF1ZXN0GjEucmVwYXNhci5hcGkuc2VydmljZXMuYmlsbGluZy52'
    'MS5HZXRPZmZlclJlc3BvbnNlEoEBCg5DcmVhdGVDaGVja291dBI2LnJlcGFzYXIuYXBpLnNlcn'
    'ZpY2VzLmJpbGxpbmcudjEuQ3JlYXRlQ2hlY2tvdXRSZXF1ZXN0GjcucmVwYXNhci5hcGkuc2Vy'
    'dmljZXMuYmlsbGluZy52MS5DcmVhdGVDaGVja291dFJlc3BvbnNl');
