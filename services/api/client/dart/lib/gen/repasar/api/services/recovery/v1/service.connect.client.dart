//
//  Generated code. Do not modify.
//  source: repasar/api/services/recovery/v1/service.proto
//

import "package:connectrpc/connect.dart" as connect;

import "start_recovery.pb.dart" as repasarapiservicesrecoveryv1start_recovery;
import "service.connect.spec.dart" as specs;
import "confirm_recovery.pb.dart"
    as repasarapiservicesrecoveryv1confirm_recovery;

extension type RecoveryServiceClient(connect.Transport _transport) {
  Future<repasarapiservicesrecoveryv1start_recovery.StartRecoveryResponse>
  startRecovery(
    repasarapiservicesrecoveryv1start_recovery.StartRecoveryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RecoveryService.startRecovery,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<repasarapiservicesrecoveryv1confirm_recovery.ConfirmRecoveryResponse>
  confirmRecovery(
    repasarapiservicesrecoveryv1confirm_recovery.ConfirmRecoveryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RecoveryService.confirmRecovery,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
