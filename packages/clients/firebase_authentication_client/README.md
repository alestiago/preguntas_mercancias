# firebase_authentication_client

Firebase implementation of [AuthenticationClient](../../repositories/authentication_repository/lib/src/client/authentication_client.dart)
for anonymous, Google and email-link sign-in. Only an app shell needs this package.
Features use the pure Dart [authentication_repository](../../repositories/authentication_repository/)
through their BLoCs, following [ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md).

## Projects

Each app shell owns its FlutterFire settings, one file per Firebase project:
`lib/firebase_options_development.dart` (`repaso-stg`) for
`main_development.dart` and `lib/firebase_options_production.dart`
(`repaso-prod-9dcc3`) for `main.dart`. The native apps differ per shell, so
the settings cannot live here. [tool/configure_firebase.sh](../../../tool/configure_firebase.sh)
registers missing apps and regenerates every file (see the
[root README](../../../README.md#firebase-projects)). It writes no
`google-services.json` or `GoogleService-Info.plist`: both projects use the
same package and bundle IDs, and the Dart settings are enough to start Auth.

The options identify a project and are not secret. Keep service accounts and
private keys out of the app.

## Starting the client

A shell passes its settings and its Android `applicationId`:

```dart
runQuizApp(
  configuration,
  authenticationClient: FirebaseAuthenticationProject.forApp(
    DefaultFirebaseOptions.currentPlatform,
    androidPackageName: 'org.example.app',
  ).startClient,
);
```

`runQuizApp` initializes the Flutter binding and awaits `startClient` for up
to 10 seconds before providing the repository; without it, the app starts
with no account. Use `const FirebaseAuthenticationProject.none()` to skip
initialization. The client uses the default Firebase app. If a shell already
owns that app, pass its Auth instance to `FirebaseAuthenticationClient.start`.

Email links return to the web app's own origin. A plain `http` origin is
accepted only on `localhost`, `127.0.0.1` or `::1`; each project authorizes
`localhost` by default. Links sent from a native app return to
`https://<project>.firebaseapp.com/` and name the app to open: the Android
package or the iOS bundle ID from the settings.

## Providers

Both projects enable Anonymous, Google and Email link sign-in.

- [Anonymous](https://firebase.google.com/docs/auth/flutter/anonymous-auth)
  starts guest sessions and works on every platform as configured.
- [Google](https://firebase.google.com/docs/auth/flutter/federated-auth) on
  the web opens a popup from the user's action and needs the serving domain
  under Authentication → Settings → Authorized domains. The native client
  uses the [Google sign-in plugin](https://pub.dev/packages/google_sign_in)
  and exchanges its ID token with Firebase. It is not set up yet: Android
  needs each signing key's SHA-1 on the project's Android app and the web
  OAuth client ID as `serverClientId`; iOS needs the settings' `iosClientId`
  and its reversed form as a URL scheme in `Info.plist`.
- [Email link](https://firebase.google.com/docs/auth/flutter/email-link-auth):
  the app handles the incoming link and supplies the original address or asks
  the user to enter it again. Keep the address out of the continuation URL.
  Native apps also need App Links or Universal Links on the project's
  domain. This package does not configure runners or route links.

## Behavior

- Each watch uses Firebase user changes, including the initial account,
  profile updates and sign-out. The repository filters duplicate profiles.
- ID tokens come from the current Firebase user on demand. The adapter
  discards SDK error payloads and exposes typed authentication failures.
- Repasar browser sessions, session limits and purchases belong outside
  this client. Signing out here only signs out of the identity providers.

Run `fvm flutter test` in this directory. The tests inject fake SDKs
and never send email or contact a Firebase project.
