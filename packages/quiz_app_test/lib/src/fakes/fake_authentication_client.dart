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

  @override
  User? get currentUser => _user.value;

  @override
  Stream<User?> watchUser() => _user.watch();

  void signIn(User user) => _user.value = user;

  @override
  Future<void> signOut() async => _user.value = null;
}
