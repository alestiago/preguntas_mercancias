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
