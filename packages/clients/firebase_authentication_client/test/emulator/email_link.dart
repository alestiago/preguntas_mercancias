// Opt-in browser test. Run through firebase emulators:exec as in the README.
import 'dart:convert';

import 'package:authentication_repository/authentication_repository.dart';
import 'package:firebase_authentication_client/development.dart';
import 'package:firebase_authentication_client/firebase_options_development.dart';
import 'package:firebase_auth_web/firebase_auth_web.dart';
import 'package:firebase_core_web/firebase_core_web.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:http/http.dart' as http;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The standalone browser test does not run the app's plugin registrant.
  FirebaseCoreWeb.registerWith(webPluginRegistrar);
  FirebaseAuthWeb.registerWith(webPluginRegistrar);

  test('guest, email sign-in, sign-out and a new guest session', () async {
    final project = DefaultFirebaseOptions.currentPlatform.projectId;
    expect(project, 'demo-repasar-dev');
    final client = await developmentAuthenticationProject()
        .startClient()
        .timeout(
          const Duration(seconds: 40),
          onTimeout: () => fail('Firebase web SDK startup timed out.'),
        );
    final repository = AuthenticationRepository(client: client!);
    await repository.signOut();
    expect(await repository.watchUser().first, isNull);
    await repository.signInAnonymously();
    final guest = (await repository.watchUser().first)!;
    expect(guest.isAnonymous, isTrue);
    expect((await repository.getIdToken())?.isNotEmpty, isTrue);

    final email =
        'learner-${DateTime.now().microsecondsSinceEpoch}@example.test';
    await repository.sendSignInLink(email: email);
    final response = await http.get(
      Uri.http('127.0.0.1:9099', '/emulator/v1/projects/$project/oobCodes'),
    );
    expect(response.statusCode, 200);
    final records = jsonDecode(response.body)['oobCodes'] as List;
    final record = records.singleWhere((entry) => entry['email'] == email);
    await repository.signInWithEmailLink(
      email: email,
      link: record['oobLink'] as String,
    );
    final account = (await repository.watchUser().first)!;
    expect(account.email, email);
    expect(account.isAnonymous, isFalse);
    await repository.signInAnonymously();
    expect(repository.currentUser, account);
    expect((await repository.getIdToken())?.isNotEmpty, isTrue);
    await repository.signOut();
    expect(await repository.getIdToken(), isNull);
    await repository.signInAnonymously();
    final nextGuest = (await repository.watchUser().first)!;
    expect(nextGuest.isAnonymous, isTrue);
    expect(nextGuest.id, isNot(guest.id));
    expect(nextGuest.id, isNot(account.id));
    await repository.signOut();
  }, timeout: const Timeout(Duration(seconds: 55)));
}
