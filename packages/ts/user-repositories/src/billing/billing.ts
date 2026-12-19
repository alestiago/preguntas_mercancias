import type { IncomingHttpHeaders } from "node:http";
import {
  orderId,
  paymentKeySchema,
  type Stores,
} from "@repasar/firebase-client";
import type { Clock } from "@repasar/ts-kit";
import { catalog, isBankId, type BankId } from "../catalog.ts";
import type { PaymentNotifications, WebCheckout } from "../clients.ts";
import { premiumDays, premiumProductId } from "../premium.ts";
import { OrdersRepository } from "./orders.ts";
import { PurchasesRepository } from "./purchases.ts";

/** What one bank's Premium costs on the web, and where checkout returns to. */
export interface WebPrice {
  amountMinor: number;
  successUrl: string;
  cancelUrl: string;
}

/** Web prices by bank. A catalog bank left out is not on sale. */
export type WebPrices = Partial<Record<BankId, WebPrice>>;

export interface BillingClients {
  /** Web purchases. Without it nothing is on sale on the web. */
  webCheckout?: WebCheckout;
  /** One per configured payment provider. */
  notifications?: readonly PaymentNotifications[];
}

/** Web prices are in euros. */
const webCurrency = "EUR";

/** What GetOffer shows: the price and term of one bank's Premium. */
export type PremiumOffer = {
  bankId: BankId;
  productId: typeof premiumProductId;
  amountMinor: number;
  currency: typeof webCurrency;
  durationDays: number;
};

export type CheckoutResult =
  | { status: "open"; orderId: string; url: string }
  /** The bank or product is not on sale. */
  | { status: "not-on-sale" }
  /** The caller's request was already paid. */
  | { status: "paid" }
  /** The order's checkout can no longer be paid. */
  | { status: "closed" };

export type NotificationResult =
  /** Not a provider we know. */
  | "unknown-provider"
  /** A known provider that is not configured: the delivery can be retried later. */
  | "unconfigured"
  /** Not authentic. */
  | "rejected"
  | "applied";

/** Web offers, checkout and every provider's payment notifications. */
export class BillingRepository {
  private readonly orders: OrdersRepository;
  private readonly purchases: PurchasesRepository;
  private readonly clients: BillingClients;
  private readonly prices: WebPrices;

  constructor(
    stores: Stores,
    clients: BillingClients,
    prices: WebPrices = {},
    clock?: Clock,
  ) {
    this.orders = new OrdersRepository(stores, clock);
    this.purchases = new PurchasesRepository(stores, clock);
    this.clients = clients;
    this.prices = prices;
  }

  /** Whether web purchases are configured. */
  get available() {
    return this.clients.webCheckout !== undefined;
  }

  /** The bank's Premium on the web, or null when it is not on sale. */
  offer(bankId: string, productId: string): PremiumOffer | null {
    const found = this.available ? this.price(bankId, productId) : null;
    if (!found) return null;
    return {
      bankId: found.bankId,
      productId: premiumProductId,
      amountMinor: found.price.amountMinor,
      currency: webCurrency,
      durationDays: premiumDays,
    };
  }

  /**
   * Opens the web checkout for one purchase request. Retrying with the same
   * `requestId` reuses its order and checkout.
   */
  async checkout(input: {
    uid: string;
    requestId: string;
    bankId: string;
    productId: string;
  }): Promise<CheckoutResult> {
    const { webCheckout } = this.clients;
    if (!webCheckout) throw new Error("Web checkout is not configured");
    const found = this.price(input.bankId, input.productId);
    if (!found) return { status: "not-on-sale" };
    const { bankId, price } = found;
    const order = await this.orders.create({
      id: orderId(input),
      uid: input.uid,
      bankId,
      productId: premiumProductId,
      amountMinor: price.amountMinor,
      currency: webCurrency,
    });
    if (order.status === "paid") return { status: "paid" };
    // The provider's idempotency key is the order ID, so a retry after a
    // failed attach finds the same checkout.
    const checkout = await webCheckout.open({
      orderId: order.id,
      checkoutRef: order.checkoutRef,
      bankId,
      productId: premiumProductId,
      name: `${catalog[bankId].name} · Premium (${premiumDays} días)`,
      amountMinor: order.amountMinor,
      currency: order.currency,
      successUrl: price.successUrl,
      cancelUrl: price.cancelUrl,
    });
    if (!checkout) return { status: "closed" };
    await this.orders.attachCheckout(order.id, checkout.ref);
    return { status: "open", orderId: order.id, url: checkout.url };
  }

  /**
   * Verifies one delivery of `provider`'s notifications and applies it.
   * Throws so the provider retries, including a refund that arrives before
   * its payment.
   */
  async receive(
    provider: string,
    body: Buffer,
    headers: IncomingHttpHeaders,
  ): Promise<NotificationResult> {
    if (!paymentKeySchema.shape.provider.safeParse(provider).success)
      return "unknown-provider";
    const notifications = this.clients.notifications?.find(
      (candidate) => candidate.provider === provider,
    );
    if (!notifications) return "unconfigured";
    const event = notifications.verify(body, headers);
    if (!event) return "rejected";
    switch (event.type) {
      case "paid":
        await this.orders.fulfill(event.settlement);
        break;
      case "refunded":
        await this.purchases.recordFullRefund(event.payment, event.refundedAt);
        break;
      case "ignored":
        break;
    }
    return "applied";
  }

  /** The web price of a catalog bank's Premium, or null when it has none. */
  private price(bankId: string, productId: string) {
    if (!isBankId(bankId) || productId !== premiumProductId) return null;
    const price = this.prices[bankId];
    return price ? { bankId, price } : null;
  }
}
