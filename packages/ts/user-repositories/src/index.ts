// The public surface. Browser code imports `./model` instead.
export {
  accountSessionLimit,
  type AccountDevice,
  type AccountKind,
  type AccountOverview,
} from "./model.ts";
export { bankIds, catalog, isBankId, type BankId } from "./catalog.ts";
export type {
  AuthClient,
  AuthDirectoryClient,
  AuthUser,
  AuthUserRecord,
  Checkout,
  CheckoutRequest,
  MailClient,
  MailMessage,
  PaidCheckout,
  PaymentEvent,
  PaymentNotifications,
  PaymentProvider,
  WebCheckout,
} from "./clients.ts";

export {
  accountKind,
  type AccountIdentity,
} from "./accounts/account-kind.ts";
export {
  AccountDirectoryRepository,
  type AccountPage,
} from "./accounts/account-directory.ts";
export {
  AccountLifecycleRepository,
  type TransferResult,
} from "./accounts/account-lifecycle.ts";
export {
  AccountSessionsRepository,
  type AccountSessionCredential,
  type OpenAccountSessionRequest,
  type OpenAccountSessionResult,
  type ReplaceAccountSessionRequest,
  type ReplacementCandidate,
} from "./accounts/account-sessions.ts";

export {
  BillingRepository,
  type BillingClients,
  type CheckoutResult,
  type NotificationResult,
  type PremiumOffer,
  type WebPrice,
  type WebPrices,
} from "./billing/billing.ts";
export { OrdersRepository } from "./billing/orders.ts";
export { PurchasesRepository, type Purchase } from "./billing/purchases.ts";

export {
  RecoveryCodesRepository,
  type RecoveryRequest,
  type RecoveryResult,
} from "./recovery/recovery-codes.ts";
export {
  RecoveryRepository,
  type RecoveryClients,
} from "./recovery/recovery.ts";
