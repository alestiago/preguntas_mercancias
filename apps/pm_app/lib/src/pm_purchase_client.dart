import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase_client/in_app_purchase_client.dart';
import 'package:quiz_app/development.dart';

/// The store Preguntas Mercancías sells Premium through on this platform, or
/// null where nothing is for sale (the web).
///
/// TODO(store-setup): once `premium` exists in App Store Connect and the Play
/// Console (PURCHASES_PLAN.md, Appendix A), drop the demo store from debug
/// builds, so they buy from the stores' sandboxes, and fill in
/// [_playLicenseKey].
PurchaseClient? createPmPurchaseClient() {
  if (kDebugMode) {
    return DemoPurchaseClient(
      store: kIsWeb ? PurchaseStore.web : _platformStore,
      // TODO(store-setup): a made-up price; the stores give the real one.
      price: const StorePrice(
        formatted: '9,99 €',
        amountMicros: 9990000,
        currencyCode: 'EUR',
      ),
    );
  }
  if (kIsWeb) {
    return null;
  }
  return switch (defaultTargetPlatform) {
    TargetPlatform.iOS => InAppPurchaseClient.appStore(),
    TargetPlatform.android => switch (_playLicenseKey) {
      final licenseKey? => InAppPurchaseClient.playStore(
        licenseKey: licenseKey,
      ),
      // Nothing for sale on Android until the key is filled in.
      null => null,
    },
    _ => null,
  };
}

PurchaseStore get _platformStore => switch (defaultTargetPlatform) {
  TargetPlatform.iOS || TargetPlatform.macOS => PurchaseStore.appStore,
  _ => PurchaseStore.playStore,
};

/// The app's base64 RSA public key, from Play Console > Monetize with Play >
/// Monetization setup > Licensing. Public: every installed app carries it.
///
/// TODO(store-setup): paste it once the app exists in the Play Console.
const String? _playLicenseKey = null;
