import 'dart:typed_data';

import 'package:connectrpc/connect.dart' as rpc;
import 'package:connectrpc/protobuf.dart';
import 'package:connectrpc/protocol/connect.dart' as connect;
import 'package:repasar_api_client/repasar_api_client.dart';
import 'package:test/test.dart';

void main() {
  test(
    'generated clients send empty protobuf messages to the v1 services',
    () async {
      final paths = <String>[];
      final transport = connect.Transport(
        baseUrl: 'https://api.example.test',
        codec: const ProtoCodec(),
        httpClient: (request) async {
          paths.add(Uri.parse(request.url).path);
          expect(
            await request.body!.expand((bytes) => bytes).toList(),
            isEmpty,
          );
          return rpc.HttpResponse(
            200,
            rpc.Headers()..add('content-type', 'application/proto'),
            Stream.value(Uint8List(0)),
            rpc.Headers(),
          );
        },
      );

      await SessionsServiceClient(transport).current(CurrentRequest());
      await EntitlementsServiceClient(transport)
          .getEntitlements(GetEntitlementsRequest());
      await BillingServiceClient(transport).getOffer(GetOfferRequest());

      expect(paths, [
        '/repasar.api.services.sessions.v1.SessionsService/Current',
        '/repasar.api.services.entitlements.v1.EntitlementsService/GetEntitlements',
        '/repasar.api.services.billing.v1.BillingService/GetOffer',
      ]);
    },
  );
}
