import 'package:authentication_repository/authentication_repository.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';

/// Supplies the provider identity to a real AuthenticationRepository in tests.
final class FakeAuthenticationClient extends Fake
    implements AuthenticationClient {
  FakeAuthenticationClient({User? user}) : _user = WatchedValue(user) {
    addTearDown(_user.close);
  }

  final WatchedValue<User?> _user;
  int guestRequests = 0;
  int signOutRequests = 0;
  Future<void> Function()? beforeGuestSignIn;
  Future<void> Function()? beforeSignOut;

  @override
  User? get currentUser => _user.value;

  @override
  Stream<User?> watchUser() => _user.watch();

  void signIn(User user) => _user.value = user;

  void reportError(AuthenticationException error) => _user.addError(error);

  @override
  Future<void> signInAnonymously() async {
    guestRequests++;
    await beforeGuestSignIn?.call();
    _user.value ??= User(id: 'guest-$guestRequests', isAnonymous: true);
  }

  @override
  Future<void> linkWithGoogle() async {
    final user = currentUser!;
    _user.value = User(id: user.id, name: user.name, email: user.email);
  }

  @override
  Future<void> signOut() async {
    signOutRequests++;
    await beforeSignOut?.call();
    _user.value = null;
  }
}
