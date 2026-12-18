import 'client/authentication_client.dart';
import 'models/authentication_exception.dart';
import 'models/user.dart';

/// Passwordless account access. The injected [AuthenticationClient] owns
/// identity restoration, credentials and any provider resources.
///
/// Operations report [AuthenticationException] on failure. Only the client's
/// identity changes determine who is signed in.
final class AuthenticationRepository {
  const AuthenticationRepository({
    required this._client,
    this._accountDeletionClient,
  });

  final AuthenticationClient _client;
  final AccountDeletionClient? _accountDeletionClient;

  /// The last known user. For the initial sign-in decision, await the first
  /// value from [watchUser] so account restoration can finish.
  User? get currentUser => _client.currentUser;

  /// The current user, then changes to the account or its profile.
  /// A null event means signed out. Token refreshes alone are ignored.
  Stream<User?> watchUser() => _client.watchUser().distinct();

  /// Call after [watchUser] reports a signed-out session. Preserve any
  /// identity that arrived between the notification and this request.
  Future<void> signInAnonymously() async {
    if (currentUser == null) await _client.signInAnonymously();
  }

  Future<void> signInWithGoogle() => _client.signInWithGoogle();

  /// Upgrade a guest in place. A conflict requires a separate, explicit
  /// transfer flow. Never fall back to signing in as the other account.
  Future<void> linkWithGoogle() async {
    final guest = currentUser;
    if (guest == null || !guest.isAnonymous) {
      throw const AuthenticationException(
        AuthenticationFailure.reauthenticationRequired,
      );
    }
    await _client.linkWithGoogle();
    if (currentUser?.id != guest.id) {
      throw const AuthenticationException(
        AuthenticationFailure.reauthenticationRequired,
      );
    }
  }

  /// Requests a link without signing the user in.
  Future<void> sendSignInLink({required String email}) async {
    await _client.sendSignInLink(email: _email(email));
  }

  /// Completes sign-in with the original link and its intended address.
  Future<void> signInWithEmailLink({
    required String email,
    required String link,
  }) async {
    if (link.trim().isEmpty) {
      throw const AuthenticationException(AuthenticationFailure.invalidLink);
    }
    await _client.signInWithEmailLink(email: _email(email), link: link);
  }

  /// Reads a token on demand. Discard it if the account changed while the
  /// provider was refreshing it.
  Future<String?> getIdToken() async {
    final id = currentUser?.id;
    if (id == null) return null;
    final token = await _client.getIdToken();
    return currentUser?.id == id ? token : null;
  }

  /// Use as the token callback for a session tied to one UID. Reject a
  /// switch both before starting a refresh and while it is in flight.
  Future<String?> getIdTokenFor(String userId) async {
    if (currentUser?.id != userId) return null;
    return getIdToken();
  }

  /// The API verifies recent authentication and clears the server session.
  /// Do not sign out a different identity that appeared during the request.
  Future<void> deleteAccount({
    required String userId,
    required bool confirm,
  }) async {
    if (!confirm) {
      throw const AuthenticationException(AuthenticationFailure.cancelled);
    }
    final client = _accountDeletionClient;
    if (client == null) {
      throw const AuthenticationException(AuthenticationFailure.unavailable);
    }
    final token = await getIdTokenFor(userId);
    if (token == null || token.isEmpty) {
      throw const AuthenticationException(
        AuthenticationFailure.reauthenticationRequired,
      );
    }
    await client.deleteAccount(token: token, confirm: confirm);
    if (currentUser?.id == userId) await signOut();
  }

  Future<void> signOut() => _client.signOut();

  String _email(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      throw const AuthenticationException(AuthenticationFailure.invalidEmail);
    }
    return trimmed;
  }
}
