# repasar_client

Connect adapters for the [v1 API](../../../services/api/README.md). Generated messages stay behind the adapters. Web shells import `package:repasar_client/web.dart` for cookie-enabled transport and `package:repasar_client/repasar_client.dart` for the adapters.

Create one transport using a trusted API origin on the same site. Allow the exact app origin in the service. In local development use the same hostname on both ports. Configure Firebase Auth and the API against the same project.

```dart
final transport = createRepasarWebTransport(apiOrigin);
final client = RepasarSessionClient(transport);
final authentication = AuthenticationRepository(
  client: firebaseClient,
  accountDeletionClient: client,
);
final key = SharedPreferencesDeviceKey(keyPrefix: storageName);
```

Once Firebase restores an identity, create repositories scoped to its UID. Wait for successful session admission before starting the store. A BLoC handles the limit, consent and navigation.

```dart
final sessions = SessionRepository(
  client: client,
  userId: user.id,
  getIdTokenFor: authentication.getIdTokenFor,
  device: deviceInfo,
  loadDeviceKey: key.load,
);
final store = StoreEntitlementRepository.web(
  keyPrefix: storageName,
  policy: policy,
  client: RepasarStoreClient(
    transport: transport,
    userId: user.id,
    bankId: bankId,
    getIdTokenFor: authentication.getIdTokenFor,
    launchCheckout: openCheckoutUrl,
  ),
);
```

Opening a Checkout URL is pending. Call `restore()` after the return and until the webhook has settled. A failed launch or ambiguous network error reuses the checkout attempt ID within the client instance. Recreate both repositories when the user changes. Stop listeners and await both repositories' `close()` first.

Run `fvm exec ./tool/verify.sh --only repasar_client` from the repository root.
