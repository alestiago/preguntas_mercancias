# firebase_authentication_client

Firebase implementation of [AuthenticationClient](../../repositories/authentication_repository/lib/src/client/authentication_client.dart)
for anonymous, Google and email-link sign-in. Only an app shell needs this package.
Features use the pure Dart [authentication_repository](../../repositories/authentication_repository/)
through their BLoCs, following [ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md).

## Development setup

The Mercancías and Enfermería `main_development.dart` entry points use
[developmentAuthenticationProject](lib/development.dart). It reads
`DefaultFirebaseOptions.currentPlatform` from the shared
[FlutterFire file](lib/firebase_options_development.dart). The email link
returns to the current web origin, keeping each app's port. The ordinary
entry points skip Firebase. Development sign-in is enabled for debug web
builds only.

The checked-in file was generated offline with placeholder values for
`demo-repasar-dev`. A `demo-` ID selects a named Firebase app and connects
Auth to `127.0.0.1:9099` before exposing the client. HTTP continuation
URLs are accepted only on loopback for demo projects. See the [launch
instructions](../../../README.md#local-firebase-authentication).

To exercise guest sessions, email-link sign-in, token retrieval and sign-out in Chrome,
run this from the repository root with the Firebase CLI installed and
port 9099 free. The test checks the demo project ID before starting Auth.

```sh
firebase emulators:exec --only auth --project demo-repasar-dev \
  'cd packages/clients/firebase_authentication_client && fvm flutter test --platform chrome test/emulator/email_link.dart'
```

## Connecting a real development project

With a registered Firebase web app, run the [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup)
from this package to replace the demo options. Use the same file for both
shells if they share a Firebase web app registration.

```sh
flutterfire configure --project=<project-id> --platforms=web \
  --web-app-id=<web-app-id> --out=lib/firebase_options_development.dart
```

Use a project ID without the `demo-` prefix. Serve each shell on an
authorized HTTPS origin or set a fixed authorized HTTPS continuation URL
in `development.dart` for local runs. Keep service accounts and private
keys out of the app. The emulator test requires the demo configuration.

## Starting the client

`runQuizApp` initializes the Flutter binding and awaits the supplied
`project.startClient` before providing the repository. For other shells,
the equivalent setup is

```dart
WidgetsFlutterBinding.ensureInitialized();
final project = FirebaseAuthenticationProject(
  options: DefaultFirebaseOptions.currentPlatform,
  emailLinkUrl: 'https://auth.example.org/finish',
);
final client = await project.startClient();
final authentication = client == null
    ? null
    : AuthenticationRepository(client: client);
```

Use `const FirebaseAuthenticationProject.none()` to skip initialization.
A cloud project uses the default Firebase app. If a shell already owns
that app, pass its Auth instance to `FirebaseAuthenticationClient.start`.

Enable [Anonymous sign-in](https://firebase.google.com/docs/auth/flutter/anonymous-auth)
in Firebase Authentication for guest sessions.
For [Google sign-in](https://firebase.google.com/docs/auth/flutter/federated-auth),
the web client opens a popup from the user's action. The native client uses
the [Google sign-in plugin](https://pub.dev/packages/google_sign_in) with the
platform's OAuth configuration and exchanges its ID token with Firebase.

For [email sign-in](https://firebase.google.com/docs/auth/flutter/email-link-auth),
enable Email/Password and Email link. The app handles the incoming link and
supplies the original address or asks the user to enter it again. Keep the
address out of the continuation URL. Native apps also need App Links or
Universal Links. This package does not configure runners or route links.

## Behavior

- Each watch uses Firebase user changes, including the initial account,
  profile updates and sign-out. The repository filters duplicate profiles.
- ID tokens come from the current Firebase user on demand. The adapter
  discards SDK error payloads and exposes typed authentication failures.
- Repasar browser sessions, session limits and purchases belong outside
  this client. Signing out here only signs out of the identity providers.

Run `fvm flutter test` in this directory. The tests inject fake SDKs
and never send email or contact a Firebase project.
