# firebase_authentication_client

Firebase implementation of [AuthenticationClient](../repositories/authentication_repository/lib/src/client/authentication_client.dart)
for Google and email-link sign-in. Only an app shell needs this package.
Features use the pure Dart [authentication_repository](../repositories/authentication_repository/)
through their BLoCs, following [ADR 0011](../../docs/decisions/0011-layers-and-repositories.md).

## Starting the client

Initialize once from the app entry point, before enabling sign-in.

```dart
WidgetsFlutterBinding.ensureInitialized();
final project = FirebaseAuthenticationProject.fromEnvironment();
final client = await project.startClient();
final authentication = client == null
    ? null
    : AuthenticationRepository(client: client);
```

By default, builds without Firebase settings return a null client and leave
Firebase uninitialized. Tests and previews can also choose
`const FirebaseAuthenticationProject.none()`. An incomplete configuration
raises an argument error. A configured project initializes the default Firebase
app and uses its Auth instance. If the shell already initializes Firebase,
construct `FirebaseAuthenticationClient.start` with that Auth instance and
the email continuation URL instead.

## Build settings

Pass one platform's public Firebase app settings with
`--dart-define-from-file`. Keep service account keys and user credentials
out of the build.

| Define | Value |
| --- | --- |
| `FIREBASE_API_KEY` | Firebase app API key |
| `FIREBASE_APP_ID` | Firebase app ID for this platform |
| `FIREBASE_MESSAGING_SENDER_ID` | Messaging sender ID |
| `FIREBASE_PROJECT_ID` | Firebase project ID |
| `FIREBASE_AUTH_DOMAIN` | Authentication domain |
| `FIREBASE_EMAIL_LINK_URL` | Fixed HTTPS continuation URL on an authorized domain |
| `FIREBASE_ANDROID_PACKAGE_NAME` | Optional Android email-link target |
| `FIREBASE_IOS_BUNDLE_ID` | Optional iOS email-link target |

Enable the chosen providers in Firebase. For [Google sign-in](https://firebase.google.com/docs/auth/flutter/federated-auth),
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
