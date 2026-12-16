import 'package:authentication_repository/authentication_repository.dart';

import '../../shared/state/action_cubit.dart';

final class SignOutCubit extends ActionCubit {
  SignOutCubit({required this.authenticationRepository});

  final AuthenticationRepository authenticationRepository;

  /// A tap on an outdated row must never sign out a different account.
  Future<bool> signOut(User account) => run(() async {
    final current = authenticationRepository.currentUser;
    if (account.isAnonymous ||
        current == null ||
        current.isAnonymous ||
        current.id != account.id) {
      return;
    }
    await authenticationRepository.signOut();
  });
}
