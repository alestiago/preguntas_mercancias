import 'client/authentication_client.dart';
import 'models/authentication_exception.dart';
import 'models/user.dart';

/// Passwordless account access. The injected [AuthenticationClient] owns
/// identity restoration, credentials and any provider resources.
///
/// Operations report [AuthenticationException] on failure. Only the client's
/// identity changes determine who is signed in.
final class AuthenticationRepository {
  const AuthenticationRepository({required this._client});

  final AuthenticationClient _client;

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

  Future<void> signOut() => _client.signOut();

  String _email(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      throw const AuthenticationException(AuthenticationFailure.invalidEmail);
    }
    return trimmed;
  }
}
