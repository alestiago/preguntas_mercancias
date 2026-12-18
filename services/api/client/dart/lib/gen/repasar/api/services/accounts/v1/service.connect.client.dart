//
//  Generated code. Do not modify.
//  source: repasar/api/services/accounts/v1/service.proto
//

import "package:connectrpc/connect.dart" as connect;

import "delete_account.pb.dart" as repasarapiservicesaccountsv1delete_account;
import "service.connect.spec.dart" as specs;
import "transfer_purchase.pb.dart"
    as repasarapiservicesaccountsv1transfer_purchase;

extension type AccountsServiceClient(connect.Transport _transport) {
  Future<repasarapiservicesaccountsv1delete_account.DeleteAccountResponse>
  deleteAccount(
    repasarapiservicesaccountsv1delete_account.DeleteAccountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountsService.deleteAccount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<repasarapiservicesaccountsv1transfer_purchase.TransferPurchaseResponse>
  transferPurchase(
    repasarapiservicesaccountsv1transfer_purchase.TransferPurchaseRequest
    input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountsService.transferPurchase,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
