import type { IncomingHttpHeaders } from "node:http";
import type { PaymentKey, Settlement } from "@repasar/firebase-client";
import type { AccountIdentity } from "./accounts/account-kind.ts";

// The external systems the repositories call (ADR 0015). Implementations live
// in `packages/ts/clients/`; Firebase Auth comes from `@repasar/firebase-client`.
// Never call one inside a Firestore transaction: transactions retry.

/** A Firebase Auth user, as far as account rules need it. */
export type AuthUser = AccountIdentity & { disabled: boolean };

/** The Firebase Auth calls account rules make. `FirebaseClient.auth` satisfies it. */
export interface AuthClient {
  getUser(uid: string): Promise<AuthUser>;
  updateUser(uid: string, properties: { disabled: boolean }): Promise<unknown>;
  deleteUser(uid: string): Promise<void>;
}

/** A Firebase Auth user as the account directory shows it. */
export type AuthUserRecord = AuthUser & {
  uid: string;
  displayName?: string;
  metadata: { creationTime: string };
};

/** Read-only Firebase Auth lookups for the admin portal. `FirebaseClient.auth` satisfies it. */
export interface AuthDirectoryClient {
  listUsers(
    maxResults?: number,
    pageToken?: string,
  ): Promise<{ users: AuthUserRecord[]; pageToken?: string }>;
  getUsers(
    identifiers: ({ uid: string } | { email: string })[],
  ): Promise<{ users: AuthUserRecord[] }>;
}

export interface MailMessage {
  to: string;
  subject: string;
  text: string;
}

/** Sends transactional email from the configured sender. */
export interface MailClient {
  send(message: MailMessage): Promise<void>;
}

export type PaymentProvider = PaymentKey["provider"];

/**
 * A provider's signed server notifications. Every provider has them: Stripe
 * webhooks now, App Store and Play Store notifications later.
 */
export interface PaymentNotifications {
  /** Recorded with each purchase, and the webhook path: `/webhooks/<provider>`. */
  readonly provider: PaymentProvider;
  /**
   * Verifies a delivery and reads it in our terms. `null` when it is not
   * authentic. Throws when an authentic event lacks details, so the provider
   * retries.
   */
  verify(body: Buffer, headers: IncomingHttpHeaders): PaymentEvent | null;
}

export type PaymentEvent =
  /** A checkout was paid: settle its order and grant Premium. */
  | { type: "paid"; settlement: Settlement }
  /** A payment was refunded in full: end its grant. */
  | { type: "refunded"; payment: PaymentKey; refundedAt: number }
  /** Authentic, with nothing to do. */
  | { type: "ignored" };

/**
 * Web purchases: a hosted checkout page per order, and receipts that can be
 * found by email. Only Stripe has them; app stores sell inside the app.
 */
export interface WebCheckout {
  /**
   * The checkout for a pending order: `request.checkoutRef` when it has one,
   * otherwise a new one, the same on retries. `null` when it can no longer be
   * paid.
   */
  open(request: CheckoutRequest): Promise<Checkout | null>;
  /** Paid checkouts for one bank whose receipt went to `email`. */
  findPaid(email: string, bankId: string): Promise<PaidCheckout[]>;
}

/** Everything a provider needs to show and settle one order. */
export interface CheckoutRequest {
  orderId: string;
  /** The checkout already attached to the order, if any. */
  checkoutRef: string | null;
  bankId: string;
  productId: "premium";
  /** The line item the buyer sees. */
  name: string;
  amountMinor: number;
  currency: string;
  successUrl: string;
  cancelUrl: string;
}

export interface Checkout {
  /** The provider's checkout ID, attached to the order. */
  ref: string;
  url: string;
}

export interface PaidCheckout {
  checkoutRef: string;
  /** The address the provider sent the receipt to. */
  receipt: string;
}
