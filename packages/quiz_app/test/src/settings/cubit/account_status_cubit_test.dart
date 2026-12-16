import 'dart:async';

import 'package:authentication_repository/authentication_repository.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/settings/cubit/account_status_cubit.dart';
import 'package:quiz_app/src/settings/cubit/sign_out_cubit.dart';
import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  const account = User(id: 'learner');
  const guest = User(id: 'existing', isAnonymous: true);
  const failure = AuthenticationException(AuthenticationFailure.unavailable);

  AccountStatusCubit watch(FakeAuthenticationClient client) {
    final cubit = AccountStatusCubit(
      authenticationRepository: AuthenticationRepository(client: client),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test(
    'waits for restoration and preserves existing accounts and guests',
    () async {
      for (final restored in [account, guest]) {
        final client = FakeAuthenticationClient(user: restored);
        final cubit = watch(client);
        expect(cubit.state, isA<AsyncLoading<User>>());
        expect(client.guestRequests, 0);
        await pumpEventQueue();
        expect(cubit.state.valueOrNull, restored);
        expect(client.guestRequests, 0);
      }
    },
  );

  test(
    'starts one guest per signed-out session and follows profile changes',
    () async {
      final client = FakeAuthenticationClient();
      final cubit = watch(client);
      await pumpEventQueue();
      final first = cubit.state.valueOrNull!;
      expect(first.isAnonymous, isTrue);
      expect(client.guestRequests, 1);
      client.signIn(User(id: first.id));
      await pumpEventQueue();
      expect(cubit.state.valueOrNull?.isAnonymous, isFalse);
      await client.signOut();
      await pumpEventQueue();
      expect(client.guestRequests, 2);
      expect(cubit.state.valueOrNull?.isAnonymous, isTrue);
      expect(cubit.state.valueOrNull?.id, isNot(first.id));
    },
  );

  test('a stream error never requests a guest over a restored user', () async {
    final client = FakeAuthenticationClient(user: account);
    final cubit = watch(client);
    await pumpEventQueue();
    client.reportError(failure);
    await pumpEventQueue();
    expect(cubit.state, isA<AsyncFailure<User>>());
    cubit.retry();
    await pumpEventQueue();
    expect(cubit.state.valueOrNull, account);
    expect(client.guestRequests, 0);
  });

  test(
    'a late guest sign-in failure cannot overwrite a newer account',
    () async {
      final pending = Completer<void>();
      final client = FakeAuthenticationClient()
        ..beforeGuestSignIn = () => pending.future;
      final cubit = watch(client);
      await pumpEventQueue();
      expect(client.guestRequests, 1);
      client.signIn(account);
      await pumpEventQueue();
      pending.completeError(failure);
      await pumpEventQueue();
      expect(cubit.state.valueOrNull, account);
    },
  );

  test(
    'sign-out ignores guests, stale account rows and repeated taps',
    () async {
      final client = FakeAuthenticationClient(user: guest);
      final cubit = SignOutCubit(
        authenticationRepository: AuthenticationRepository(client: client),
      );
      addTearDown(cubit.close);
      await cubit.signOut(guest);
      client.signIn(account);
      await cubit.signOut(const User(id: 'old'));
      expect(client.signOutRequests, 0);
      final pending = Completer<void>();
      client.beforeSignOut = () => pending.future;
      final signOut = cubit.signOut(account);
      await cubit.signOut(account);
      expect(cubit.isBusy, isTrue);
      expect(client.signOutRequests, 1);
      pending.complete();
      await signOut;
      expect(client.currentUser, isNull);
    },
  );
}
