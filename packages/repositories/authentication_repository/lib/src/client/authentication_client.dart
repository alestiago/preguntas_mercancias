import '../models/authentication_exception.dart';
import '../models/user.dart';

/// The identity provider adapter. Implementations translate provider users
/// into [User] and provider failures into [AuthenticationException].
abstract interface class AuthenticationClient {
  /// The latest known account. Can be null while restoring a previous sign-in.
  User? get currentUser;

  /// Each listener receives the restored identity first (null if signed out),
  /// then changes, including changes made outside the app.
  Stream<User?> watchUser();

  Future<void> signInAnonymously();

  Future<void> signInWithGoogle();

  /// Attach Google to the current guest without switching accounts.
  Future<void> linkWithGoogle();

  Future<void> sendSignInLink({required String email});

  Future<void> signInWithEmailLink({
    required String email,
    required String link,
  });

  /// Returns a current token for the signed-in user, refreshing it if needed,
  /// or null when signed out.
  Future<String?> getIdToken();

  Future<void> signOut();
}

/// Deletes an account through the API, including its sessions and associated
/// records. A provider-only deletion would skip this cleanup.
abstract interface class AccountDeletionClient {
  Future<void> deleteAccount({required String token, required bool confirm});
}
