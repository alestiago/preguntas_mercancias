/// Browser-only transport for all Repasar services.
library;

import 'package:connectrpc/connect.dart' as rpc;
import 'package:connectrpc/protobuf.dart';
import 'package:connectrpc/protocol/connect.dart' as connect;
import 'package:connectrpc/web.dart' as web;

/// Use an app-configured API origin. The browser manages the HttpOnly cookie.
rpc.Transport createRepasarWebTransport(Uri origin) {
  final local =
      origin.scheme == 'http' &&
      const {'localhost', '127.0.0.1'}.contains(origin.host);
  if ((!local && origin.scheme != 'https') ||
      origin.host.isEmpty ||
      origin.userInfo.isNotEmpty ||
      origin.hasQuery ||
      origin.hasFragment ||
      (origin.path.isNotEmpty && origin.path != '/')) {
    throw ArgumentError(
      'Expected an HTTPS origin or a loopback development origin.',
    );
  }
  return connect.Transport(
    baseUrl: origin.origin,
    codec: const ProtoCodec(),
    httpClient: web.createHttpClient(credentials: 'include'),
  );
}
