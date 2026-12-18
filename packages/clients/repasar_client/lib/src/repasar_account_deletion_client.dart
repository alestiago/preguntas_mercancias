import 'package:authentication_repository/authentication_repository.dart';
import 'package:connectrpc/connect.dart' as rpc;
import 'package:repasar_api_client/repasar_api_client.dart' as api;

import 'connect.dart';

/// [AccountDeletionClient] over the Accounts service. The API also ends the
/// account's sessions and detaches its purchases.
final class RepasarAccountDeletionClient implements AccountDeletionClient {
  RepasarAccountDeletionClient(rpc.Transport transport)
    : _accounts = api.AccountsServiceClient(transport);

  final api.AccountsServiceClient _accounts;

  @override
  Future<void> deleteAccount({required String token, required bool confirm}) =>
      translateErrors<void, AuthenticationException>(
        () => _accounts.deleteAccount(
          api.DeleteAccountRequest(confirm: confirm),
          headers: bearer(token),
        ),
        (code) => AuthenticationException(
          code == rpc.Code.unauthenticated
              ? AuthenticationFailure.reauthenticationRequired
              : AuthenticationFailure.unavailable,
        ),
      );
}
