import 'package:authentication_repository/authentication_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  const account = User(id: 'learner', name: 'Ana', email: 'ana@example.test');
  const failure = AuthenticationException(AuthenticationFailure.unavailable);

  Future<void> openSettings(
    WidgetTester tester, [
    FakeAuthenticationClient? client,
  ]) async {
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      examRepository: FakeExamRepository.closedAfterTest(),
      authenticationRepository: client == null
          ? null
          : AuthenticationRepository(client: client),
    );
    await QuizAppRobot(tester).openSettings();
  }

  testWidgets('hides Cuenta when the app has no provider', (tester) async {
    await openSettings(tester);
    expect(find.text('Cuenta'), findsNothing);
    expect(find.text('Cerrar sesión'), findsNothing);
    expect(find.text('Estudio'), findsOneWidget);
  });

  testWidgets(
    'shows a guest, then a profile and returns to a new guest on logout',
    (tester) async {
      final client = FakeAuthenticationClient();
      await openSettings(tester, client);
      expect(find.text('Cuenta'), findsOneWidget);
      expect(find.text('Invitado'), findsOneWidget);
      expect(find.text('Sesión anónima'), findsOneWidget);
      expect(find.text('Cerrar sesión'), findsNothing);
      client.signIn(account);
      await tester.pumpAndSettle();
      expect(find.text('Ana'), findsOneWidget);
      expect(find.text('ana@example.test'), findsOneWidget);
      expect(find.text('Invitado'), findsNothing);
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(client.signOutRequests, 1);
      expect(client.guestRequests, 2);
      expect(find.text('Invitado'), findsOneWidget);
      expect(find.text('ana@example.test'), findsNothing);
      expect(find.text('Cerrar sesión'), findsNothing);
    },
  );

  testWidgets('an account without profile fields can still sign out', (
    tester,
  ) async {
    final client = FakeAuthenticationClient(user: const User(id: 'learner'));
    await openSettings(tester, client);
    expect(find.text('Sesión iniciada'), findsOneWidget);
    expect(find.text('Cerrar sesión'), findsOneWidget);
    expect(find.text('learner'), findsNothing);
  });

  testWidgets('a failed guest request can be retried without blocking study', (
    tester,
  ) async {
    final client = FakeAuthenticationClient()
      ..beforeGuestSignIn = () async => throw failure;
    await openSettings(tester, client);
    expect(find.text('Estudio'), findsOneWidget);
    expect(find.text('Invitado'), findsNothing);
    expect(find.text('Cerrar sesión'), findsNothing);
    client.beforeGuestSignIn = null;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Invitado'), findsOneWidget);
    expect(client.guestRequests, 2);
  });

  testWidgets('a failed logout keeps the profile and allows retry', (
    tester,
  ) async {
    final client = FakeAuthenticationClient(user: account)
      ..beforeSignOut = () async => throw failure;
    await openSettings(tester, client);
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(
      find.text('No se pudo cerrar la sesión. Inténtalo de nuevo.'),
      findsOneWidget,
    );
    expect(find.text('Ana'), findsOneWidget);
    expect(client.guestRequests, 0);
    client.beforeSignOut = null;
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Invitado'), findsOneWidget);
  });
}
