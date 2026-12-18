import 'package:connectrpc/connect.dart' as rpc;
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:repasar_api_client/repasar_api_client.dart' as api;

import 'connect.dart';

/// [PurchaseOwnershipClient] over the Recovery and Accounts services. Every
/// call first checks that the cookie still belongs to [userId]. The shell
/// supplies proof for the destination account.
final class RepasarPurchaseOwnershipClient implements PurchaseOwnershipClient {
  RepasarPurchaseOwnershipClient({
    required rpc.Transport transport,
    required this.userId,
    required this.bankId,
    required this._getIdTokenFor,
  }) : _sessions = api.SessionsServiceClient(transport),
       _recovery = api.RecoveryServiceClient(transport),
       _accounts = api.AccountsServiceClient(transport) {
    if (userId.isEmpty || bankId.isEmpty) {
      throw ArgumentError('An account and bank are required.');
    }
  }

  @override
  final String userId;

  /// The bank whose receipts recovery searches.
  final String bankId;
  final Future<String?> Function(String userId) _getIdTokenFor;
  final api.SessionsServiceClient _sessions;
  final api.RecoveryServiceClient _recovery;
  final api.AccountsServiceClient _accounts;

  @override
  Future<String> startRecovery(String email) => _call(() async {
    final result = await _recovery.startRecovery(
      api.StartRecoveryRequest(email: email, bankId: bankId),
    );
    if (result.requestId.isEmpty) {
      throw const OwnershipException(OwnershipFailure.unavailable);
    }
    return result.requestId;
  });

  @override
  Future<bool> confirmRecovery({
    required String requestId,
    required String code,
    required bool confirm,
  }) => _call(
    () async => (await _recovery.confirmRecovery(
      api.ConfirmRecoveryRequest(
        requestId: requestId,
        code: code,
        confirm: confirm,
      ),
    )).requiresReview,
  );

  @override
  Future<bool> transferPurchase({
    required String purchaseId,
    required String sourceToken,
    required bool consent,
  }) => _call(() async {
    final token = await _getIdTokenFor(userId);
    if (token == null || token.isEmpty) {
      throw const OwnershipException(OwnershipFailure.unauthenticated);
    }
    final headers = bearer(token)
      ..add('x-repasar-source-token', 'Bearer $sourceToken');
    return (await _accounts.transferPurchase(
      api.TransferPurchaseRequest(purchaseId: purchaseId, consent: consent),
      headers: headers,
    )).requiresReview;
  });

  Future<T> _call<T>(Future<T> Function() call) =>
      translateErrors<T, OwnershipException>(
        () async {
          await currentHandle(_sessions, userId);
          return call();
        },
        (code) => OwnershipException(switch (code) {
          rpc.Code.unauthenticated => OwnershipFailure.unauthenticated,
          rpc.Code.resourceExhausted => OwnershipFailure.throttled,
          rpc.Code.permissionDenied ||
          rpc.Code.invalidArgument ||
          rpc.Code.failedPrecondition => OwnershipFailure.invalid,
          _ => OwnershipFailure.unavailable,
        }),
      );
}
