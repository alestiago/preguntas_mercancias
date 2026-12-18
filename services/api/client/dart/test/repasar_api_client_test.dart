import 'dart:typed_data';

import 'package:connectrpc/connect.dart' as rpc;
import 'package:connectrpc/protobuf.dart';
import 'package:connectrpc/protocol/connect.dart' as connect;
import 'package:repasar_api_client/repasar_api_client.dart';
import 'package:test/test.dart';

void main() {
  test('v1 clients serialize requests and decode a session limit', () async {
    final paths = <String>[];
    final transport = connect.Transport(
      baseUrl: 'https://api.example.test',
      codec: const ProtoCodec(),
      httpClient: (request) async {
        final path = Uri.parse(request.url).path;
        paths.add(path);
        final bytes = await request.body!.expand((bytes) => bytes).toList();
        expect(bytes, isNotEmpty);
        var output = Uint8List(0);
        if (path.endsWith('/Open')) {
          final input = OpenRequest.fromBuffer(bytes);
          expect(input.device.kind, DeviceKind.DEVICE_KIND_PHONE);
          output = OpenResponse(
            limit: SessionLimit(
              choices: [Replacement(label: 'Browser', challenge: 'challenge')],
            ),
          ).writeToBuffer();
        }
        return rpc.HttpResponse(
          200,
          rpc.Headers()..add('content-type', 'application/proto'),
          Stream.value(output),
          rpc.Headers(),
        );
      },
    );
    final opened = await SessionsServiceClient(transport).open(
      OpenRequest(
        device: Device(name: 'Phone', kind: DeviceKind.DEVICE_KIND_PHONE),
      ),
    );
    expect(opened.limit.choices.single.challenge, 'challenge');
    await EntitlementsServiceClient(transport)
        .getEntitlements(GetEntitlementsRequest(bankId: 'mercancias'));
    await BillingServiceClient(transport)
        .getOffer(GetOfferRequest(bankId: 'mercancias', productId: 'premium'));
    await RecoveryServiceClient(transport).startRecovery(
      StartRecoveryRequest(email: 'guest@example.com', bankId: 'mercancias'),
    );
    await AccountsServiceClient(transport)
        .deleteAccount(DeleteAccountRequest(confirm: true));
    expect(paths, [
      '/repasar.api.services.sessions.v1.SessionsService/Open',
      '/repasar.api.services.entitlements.v1.EntitlementsService/GetEntitlements',
      '/repasar.api.services.billing.v1.BillingService/GetOffer',
      '/repasar.api.services.recovery.v1.RecoveryService/StartRecovery',
      '/repasar.api.services.accounts.v1.AccountsService/DeleteAccount',
    ]);
  });
}
