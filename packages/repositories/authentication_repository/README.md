# authentication_repository

Pure Dart account identity and passwordless sign-in for the shared apps.
The app supplies an `AuthenticationClient` and owns its lifetime. Keep the
provider SDK in that adapter. See [ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md).

```dart
final repository = AuthenticationRepository(client: client);
final user = await repository.watchUser().first;
if (user == null) {
  await repository.sendSignInLink(email: email);
}
```

Each listener receives the restored identity first, then changes to the user
or profile. A null event means signed out. The synchronous `currentUser`
can also be null during startup. Cancel subscriptions when the consumer closes.

After a signed-out event, `signInAnonymously()` starts a guest session if the
provider still has no user. Guests have an ID and `User.isAnonymous == true`.
Use that flag even when the profile has no email or name. A provider user
with missing profile fields can still be a regular account.

Use `linkWithGoogle()` for an existing guest to retain the guest UID and
purchases. An `accountAlreadyLinked` conflict leaves the guest signed in
for an explicit transfer decision.

Use `signInWithGoogle()` or complete an email sign-in with
`signInWithEmailLink(email: email, link: link)`. Both email operations trim
outer whitespace and preserve case. The client handles address and link
verification. Provider errors map to `AuthenticationException` with an
`AuthenticationFailure` reason, including cancellation.

`getIdToken()` reads from the client on demand. A signed-out caller gets
null, as does a caller whose account ID changed during the read.
`signOut()` signs out of the identity provider. The API owns browser sessions
and their limits. Purchase access belongs to the entitlement repository.

Pass `getIdTokenFor` to an account-scoped session or web store. It returns
null if the requested UID differs from the current user. Inject an
`AccountDeletionClient` to enable `deleteAccount(userId: ..., confirm: true)`.
The API verifies recent authentication and performs cleanup. After a successful
deletion the repository signs out only if the deleted UID is still current.
