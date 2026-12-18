import 'dart:convert';
import 'dart:typed_data';

import 'package:connectrpc/connect.dart' as rpc;
import 'package:connectrpc/protobuf.dart';
import 'package:connectrpc/protocol/connect.dart' as connect;
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:repasar_api_client/repasar_api_client.dart' as api;
import 'package:repasar_client/repasar_client.dart';
import 'package:account_session_repository/account_session_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

const phone = (name: 'Phone', platform: 'iOS', kind: DeviceKind.phone);
final session = api.Session(
  uid: 'owner',
  handle: 'active',
  expiresAtMs: Int64(2100000000000),
  bankId: 'mercancias',
);
final paid = DateTime.utc(2025);
final end = DateTime.utc(2035);

rpc.Transport transport(
  Uint8List Function(String method, List<int> body, rpc.Headers headers)
  respond,
) => connect.Transport(
  baseUrl: 'https://example.test',
  codec: const ProtoCodec(),
  httpClient: (request) async {
    final bytes = await request.body!.expand((chunk) => chunk).toList();
    final method = Uri.parse(request.url).pathSegments.last;
    try {
      final result = respond(method, bytes, request.header);
      return rpc.HttpResponse(
        200,
        rpc.Headers()..add('content-type', 'application/proto'),
        Stream.value(result),
        rpc.Headers(),
      );
    } on _Failure catch (failure) {
      final json = jsonEncode({
        'code': failure.code,
        'message': 'sensitive error',
      });
      return rpc.HttpResponse(
        failure.status,
        rpc.Headers()..add('content-type', 'application/json'),
        Stream.value(utf8.encode(json)),
        rpc.Headers(),
      );
    }
  },
);

final class _Failure {
  const _Failure(this.status, this.code);
  final int status;
  final String code;
}

void main() {
  test('Connect exchange, selection, history, activity and deletion use the correct fields', () async {
    final calls = <String>[];
    final sessionTransport = transport((method, bytes, headers) {
      calls.add(method);
      expect(headers.get('connect-protocol-version')?.single, '1');
      expect(
        headers.get('authorization')?.single,
        {'Open', 'Replace', 'DeleteAccount'}.contains(method)
            ? 'Bearer proof'
            : null,
      );
      switch (method) {
        case 'Open':
          final request = api.OpenRequest.fromBuffer(bytes);
          expect(request.device.key, 'key');
          expect(request.device.kind, api.DeviceKind.DEVICE_KIND_PHONE);
          expect(request.bankId, 'mercancias');
          return api.OpenResponse(
            limit: api.SessionLimit(
              choices: [
                api.Replacement(
                  label: 'Old',
                  challenge: 'opaque',
                  lastActiveAtMs: Int64(123456),
                ),
              ],
            ),
          ).writeToBuffer();
        case 'Replace':
          final request = api.ReplaceRequest.fromBuffer(bytes);
          expect(request.challenge, 'opaque');
          expect(request.device.key, 'key');
          expect(request.bankId, 'mercancias');
          return api.ReplaceResponse(session: session).writeToBuffer();
        case 'Current':
          return api.CurrentResponse(session: session).writeToBuffer();
        case 'List':
          return api.ListResponse(
            limit: 2,
            devices: [
              api.DeviceHistory(
                name: 'Phone',
                platform: 'iOS',
                kind: api.DeviceKind.DEVICE_KIND_PHONE,
                current: true,
                handle: 'active',
                status: api.SessionStatus.SESSION_STATUS_ACTIVE,
                firstSeenAtMs: Int64(10),
                lastActiveAtMs: Int64(12),
              ),
            ],
          ).writeToBuffer();
        case 'RecordActivity':
          return api.RecordActivityResponse(updated: true).writeToBuffer();
        case 'Revoke':
          expect(api.RevokeRequest.fromBuffer(bytes).handle, 'other');
          return api.RevokeResponse().writeToBuffer();
        case 'DeleteAccount':
          expect(api.DeleteAccountRequest.fromBuffer(bytes).confirm, isTrue);
          return api.DeleteAccountResponse().writeToBuffer();
        default:
          throw StateError(method);
      }
    });
    final client = RepasarAccountSessionClient(
      sessionTransport,
      bankId: 'mercancias',
    );
    final limit = await client.open(
      token: 'proof',
      deviceKey: 'key',
      device: phone,
    ) as AccountSessionLimit;
    final choice = limit.choices.single;
    expect(choice.lastActiveAt.isUtc, isTrue);
    final active = await client.replace(
      token: 'proof',
      deviceKey: 'key',
      device: phone,
      challenge: choice.challenge,
    );
    expect(active.userId, 'owner');
    expect(
      (await client.current())!.expiresAt.millisecondsSinceEpoch,
      2100000000000,
    );
    final history = await client.list();
    expect(history.limit, 2);
    expect(history.devices.single.info, phone);
    expect(history.devices.single.lastActiveAt.millisecondsSinceEpoch, 12);
    expect(await client.recordActivity(), isTrue);
    await client.revoke('other');
    await RepasarAccountDeletionClient(sessionTransport)
        .deleteAccount(token: 'proof', confirm: true);
    expect(calls, [
      'Open',
      'Replace',
      'Current',
      'List',
      'RecordActivity',
      'Revoke',
      'DeleteAccount',
    ]);
  });

  test('a session for another product is an invalid response', () async {
    final client = RepasarAccountSessionClient(
      transport(
        (_, _, _) => api.CurrentResponse(
          session: session.deepCopy()..bankId = 'scs_enfermero',
        ).writeToBuffer(),
      ),
      bankId: 'mercancias',
    );
    await expectLater(
      client.current(),
      throwsA(
        isA<AccountSessionException>().having(
          (e) => e.failure,
          'failure',
          AccountSessionFailure.invalidResponse,
        ),
      ),
    );
    expect(
      () => RepasarAccountSessionClient(
        transport((_, _, _) => Uint8List(0)),
        bankId: '',
      ),
      throwsArgumentError,
    );
  });

  test(
    'missing cookies, stale choices and malformed sessions are distinct',
    () async {
      final client = RepasarAccountSessionClient(
        bankId: 'mercancias',
        transport((method, _, _) {
          if (method == 'Current') throw const _Failure(401, 'unauthenticated');
          if (method == 'Replace') {
            throw const _Failure(400, 'failed_precondition');
          }
          return api.OpenResponse().writeToBuffer();
        }),
      );
      expect(await client.current(), isNull);
      await expectLater(
        client.replace(
          token: 'proof',
          deviceKey: 'key',
          device: phone,
          challenge: 'challenge',
        ),
        throwsA(
          isA<AccountSessionException>().having(
            (e) => e.failure,
            'failure',
            AccountSessionFailure.stale,
          ),
        ),
      );
      await expectLater(
        client.open(token: 'proof', deviceKey: 'key', device: phone),
        throwsA(
          isA<AccountSessionException>().having(
            (e) => e.failure,
            'failure',
            AccountSessionFailure.invalidResponse,
          ),
        ),
      );
    },
  );

  group('web store', () {
    late RepasarStoreClient client;
    late RepasarPurchaseOwnershipClient ownership;
    late _Store apiStore;
    late List<Uri> urls;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      urls = [];
      apiStore = _Store();
      client = RepasarStoreClient(
        transport: transport(apiStore.respond),
        userId: 'owner',
        bankId: 'mercancias',
        launchCheckout: (url) async {
          urls.add(url);
        },
      );
      ownership = RepasarPurchaseOwnershipClient(
        transport: transport(apiStore.respond),
        userId: 'owner',
        bankId: 'mercancias',
        getIdTokenFor: (id) async => id == 'owner' ? 'destination' : null,
      );
    });

    StoreEntitlementRepository repository() {
      final result = StoreEntitlementRepository.web(
        client: client,
        ownershipClient: ownership,
        keyPrefix: 'demo',
        policy: FeaturePolicy.unrestricted,
      );
      addTearDown(result.close);
      return result;
    }

    test('a checkout retry reuses its order key and only server grants unlock Premium', () async {
      final store = repository();
      final offer = (await store.offerFor(Entitlement.premium))!;
      expect(offer.price.amountMicros, 9990000);
      expect(offer.price.formatted, contains('9,99'));
      apiStore.failCheckout = true;
      expect(await store.buy(offer), isA<FailedPurchaseOutcome>());
      apiStore.failCheckout = false;
      expect(await store.buy(offer), isA<PendingPurchaseOutcome>());
      expect(urls.single.host, 'checkout.stripe.com');
      expect(apiStore.requests.length, 2);
      expect(apiStore.requests.toSet().length, 1);
      expect(await store.restore(), isEmpty);
      apiStore.granted = true;
      expect(await store.restore(), {Entitlement.premium});
      final purchase = (await store.watchPurchases().first).single;
      expect(purchase.endsAt, end);
      expect(purchase.transactionId, 'purchase');
      expect(purchase.store, StorePlatform.web);
      apiStore.granted = false;
      expect(await store.restore(), isEmpty);
    });

    test(
      'a cookie switch during a fetch cannot populate the wrong account',
      () async {
        apiStore.switchAccount = true;
        apiStore.granted = true;
        await expectLater(
          client.fetchOwnedPurchases(),
          throwsA(isA<StoreClientException>()),
        );
        await expectLater(
          client.startPurchase('premium'),
          throwsA(isA<StoreClientException>()),
        );
        expect(urls, isEmpty);
      },
    );

    test('recovery requires consent, preserves leading zeroes and synchronizes the grant', () async {
      final store = repository();
      final requestId = await store.startRecovery(' guest@example.org ');
      await expectLater(
        store.confirmRecovery(
          requestId: requestId,
          code: '00123456',
          confirm: false,
        ),
        throwsA(isA<OwnershipException>()),
      );
      expect(apiStore.granted, isFalse);
      expect(
        await store.confirmRecovery(
          requestId: requestId,
          code: '00123456',
          confirm: true,
        ),
        OwnershipOutcome.applied,
      );
      expect((await store.watchPurchases().first).single.endsAt, end);
    });

    test(
      'a completed recovery needs only a read retry after a sync failure',
      () async {
        final store = repository();
        await store.restore();
        apiStore.offlineAfterRecovery = true;
        final requestId = await store.startRecovery('guest@example.org');
        final outcome = await store.confirmRecovery(
          requestId: requestId,
          code: '00123456',
          confirm: true,
        );
        expect(outcome, OwnershipOutcome.refreshPending);
        apiStore.offlineAfterRecovery = false;
        expect(await store.restore(), {Entitlement.premium});
        expect(apiStore.confirmations, 1);
      },
    );

    test(
      'recovery and transfers need an ownership client for the same account',
      () async {
        expect(
          () => StoreEntitlementRepository.web(
            client: client,
            ownershipClient: RepasarPurchaseOwnershipClient(
              transport: transport(apiStore.respond),
              userId: 'other',
              bankId: 'mercancias',
              getIdTokenFor: (_) async => null,
            ),
            keyPrefix: 'demo',
            policy: FeaturePolicy.unrestricted,
          ),
          throwsArgumentError,
        );
        final storeOnly = StoreEntitlementRepository.web(
          client: client,
          keyPrefix: 'demo',
          policy: FeaturePolicy.unrestricted,
        );
        addTearDown(storeOnly.close);
        await expectLater(
          storeOnly.startRecovery('guest@example.org'),
          throwsA(
            isA<OwnershipException>().having(
              (e) => e.failure,
              'failure',
              OwnershipFailure.unavailable,
            ),
          ),
        );
      },
    );

    test('an unsafe Checkout redirect never reaches the launcher', () async {
      apiStore.checkoutUrl = 'http://example.test/checkout';
      await expectLater(
        client.startPurchase('premium'),
        throwsA(isA<StoreClientException>()),
      );
      expect(urls, isEmpty);
    });

    test('transfer requires both proofs and reports review without granting access', () async {
      final store = repository();
      await expectLater(
        store.transferPurchase(
          purchaseId: 'purchase',
          sourceToken: 'source',
          consent: false,
        ),
        throwsA(isA<OwnershipException>()),
      );
      expect(apiStore.transfers, 0);
      expect(
        await store.transferPurchase(
          purchaseId: 'purchase',
          sourceToken: 'source',
          consent: true,
        ),
        OwnershipOutcome.requiresReview,
      );
      expect(apiStore.transfers, 1);
      expect(await store.watchPurchases().first, isEmpty);
    });
  });
}

final class _Store {
  String checkoutUrl = 'https://checkout.stripe.com/demo';
  bool offlineAfterRecovery = false;
  int confirmations = 0;
  bool failCheckout = false;
  bool granted = false;
  bool switchAccount = false;
  bool switched = false;
  int transfers = 0;
  final requests = <String>[];

  Uint8List respond(String method, List<int> bytes, rpc.Headers headers) {
    switch (method) {
      case 'Current':
        return api.CurrentResponse(
          session: switched
              ? api.Session(uid: 'other', handle: 'new')
              : session,
        ).writeToBuffer();
      case 'GetOffer':
        return api.GetOfferResponse(
          bankId: 'mercancias',
          productId: 'premium',
          currency: 'EUR',
          amountMinor: 999,
          durationDays: 365,
        ).writeToBuffer();
      case 'CreateCheckout':
        final request = api.CreateCheckoutRequest.fromBuffer(bytes);
        requests.add(request.requestId);
        expect(request.bankId, 'mercancias');
        expect(request.productId, 'premium');
        if (failCheckout) throw const _Failure(503, 'unavailable');
        return api.CreateCheckoutResponse(
          orderId: 'order',
          checkoutUrl: checkoutUrl,
        ).writeToBuffer();
      case 'GetEntitlements':
        if (offlineAfterRecovery && confirmations > 0) {
          throw const _Failure(503, 'unavailable');
        }
        if (switchAccount) switched = true;
        return api.GetEntitlementsResponse(
          bankId: 'mercancias',
          grants: [
            if (granted)
              api.GetEntitlementsResponse_Grant(
                purchaseId: 'purchase',
                productId: 'premium',
                paidAtMs: Int64(paid.millisecondsSinceEpoch),
                expiresAtMs: Int64(end.millisecondsSinceEpoch),
              ),
          ],
        ).writeToBuffer();
      case 'StartRecovery':
        expect(
          api.StartRecoveryRequest.fromBuffer(bytes).email,
          'guest@example.org',
        );
        return api.StartRecoveryResponse(requestId: 'receipt').writeToBuffer();
      case 'ConfirmRecovery':
        confirmations++;
        final input = api.ConfirmRecoveryRequest.fromBuffer(bytes);
        expect(input.requestId, 'receipt');
        expect(input.code, '00123456');
        expect(input.confirm, isTrue);
        granted = true;
        return api.ConfirmRecoveryResponse().writeToBuffer();
      case 'TransferPurchase':
        expect(headers.get('authorization')?.single, 'Bearer destination');
        expect(headers.get('x-repasar-source-token')?.single, 'Bearer source');
        expect(api.TransferPurchaseRequest.fromBuffer(bytes).consent, isTrue);
        transfers++;
        return api.TransferPurchaseResponse(requiresReview: true)
            .writeToBuffer();
      default:
        throw StateError(method);
    }
  }
}
