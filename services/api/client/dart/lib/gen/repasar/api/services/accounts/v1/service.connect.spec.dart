//
//  Generated code. Do not modify.
//  source: repasar/api/services/accounts/v1/service.proto
//

import "package:connectrpc/connect.dart" as connect;

import "delete_account.pb.dart" as repasarapiservicesaccountsv1delete_account;
import "transfer_purchase.pb.dart"
    as repasarapiservicesaccountsv1transfer_purchase;

abstract final class AccountsService {
  /// Fully-qualified name of the AccountsService service.
  static const name = 'repasar.api.services.accounts.v1.AccountsService';

  static const deleteAccount = connect.Spec(
    '/$name/DeleteAccount',
    connect.StreamType.unary,
    repasarapiservicesaccountsv1delete_account.DeleteAccountRequest.new,
    repasarapiservicesaccountsv1delete_account.DeleteAccountResponse.new,
  );

  static const transferPurchase = connect.Spec(
    '/$name/TransferPurchase',
    connect.StreamType.unary,
    repasarapiservicesaccountsv1transfer_purchase.TransferPurchaseRequest.new,
    repasarapiservicesaccountsv1transfer_purchase.TransferPurchaseResponse.new,
  );
}
