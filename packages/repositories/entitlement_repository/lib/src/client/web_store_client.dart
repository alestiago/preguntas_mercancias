import 'store_client.dart';

/// The web store: one recipient account and bank for the lifetime of the
/// client. Implementations check that the cookie still belongs to this user.
abstract interface class WebStoreClient implements StoreClient {
  String get userId;
  String get bankId;
}
