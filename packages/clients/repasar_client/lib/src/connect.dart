import 'package:connectrpc/connect.dart' as rpc;
import 'package:repasar_api_client/repasar_api_client.dart' as api;

/// Proof of a recent Firebase sign-in, as the API expects it.
rpc.Headers bearer(String token, [rpc.Headers? headers]) =>
    (headers ?? rpc.Headers())..add('authorization', 'Bearer $token');

/// Runs [call] and reports every failure as [E], so Connect errors and
/// generated messages never leave the adapter. Errors that already are [E]
/// pass through. Connect errors are translated from their code, and anything
/// else from null.
Future<T> translateErrors<T, E extends Object>(
  Future<T> Function() call,
  E Function(rpc.Code? code) translate,
) async {
  try {
    return await call();
  } on E {
    rethrow;
  } on rpc.ConnectException catch (error) {
    throw translate(error.code);
  } on Object {
    throw translate(null);
  }
}

/// The handle of the cookie's session. Fails as unauthenticated when the
/// cookie belongs to an account other than [userId], for example after
/// another tab signed in.
Future<String> currentHandle(
  api.SessionsServiceClient sessions,
  String userId,
) async {
  final session = (await sessions.current(api.CurrentRequest())).session;
  if (session.uid != userId || session.handle.isEmpty) {
    throw rpc.ConnectException(rpc.Code.unauthenticated, 'Account changed');
  }
  return session.handle;
}
