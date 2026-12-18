//
//  Generated code. Do not modify.
//  source: repasar/api/services/recovery/v1/service.proto
//

import "package:connectrpc/connect.dart" as connect;

import "start_recovery.pb.dart" as repasarapiservicesrecoveryv1start_recovery;
import "confirm_recovery.pb.dart"
    as repasarapiservicesrecoveryv1confirm_recovery;

abstract final class RecoveryService {
  /// Fully-qualified name of the RecoveryService service.
  static const name = 'repasar.api.services.recovery.v1.RecoveryService';

  static const startRecovery = connect.Spec(
    '/$name/StartRecovery',
    connect.StreamType.unary,
    repasarapiservicesrecoveryv1start_recovery.StartRecoveryRequest.new,
    repasarapiservicesrecoveryv1start_recovery.StartRecoveryResponse.new,
  );

  static const confirmRecovery = connect.Spec(
    '/$name/ConfirmRecovery',
    connect.StreamType.unary,
    repasarapiservicesrecoveryv1confirm_recovery.ConfirmRecoveryRequest.new,
    repasarapiservicesrecoveryv1confirm_recovery.ConfirmRecoveryResponse.new,
  );
}
