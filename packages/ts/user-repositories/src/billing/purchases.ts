import {
  Timestamp,
  purchaseId,
  verifiedPaymentSchema,
  type PaymentKey,
  type PurchaseDocument,
  type VerifiedPayment,
} from "@repasar/firebase-client";
import { isUnixMillis } from "@repasar/ts-kit";
import { eligible, sameOffer, settledPurchase } from "../premium.ts";
import { StoreRepository } from "../store-repository.ts";

export type Purchase = {
  id: string;
  bankId: string;
  productId: PurchaseDocument["productId"];
  provider: PaymentKey["provider"];
  amountMinor: number;
  currency: string;
  paidAt: number;
  expiresAt: number;
  refundedAt: number | null;
};

function toPurchase(record: PurchaseDocument): Purchase {
  return {
    id: purchaseId(record),
    bankId: record.bankId,
    productId: record.productId,
    provider: record.provider,
    amountMinor: record.amountMinor,
    currency: record.currency,
    paidAt: record.paidAt.toMillis(),
    expiresAt: record.expiresAt.toMillis(),
    refundedAt: record.refundedAt?.toMillis() ?? null,
  };
}

/** Settled payments of every provider, and the Premium they grant. */
export class PurchasesRepository extends StoreRepository {
  /** Record an already verified payment. Replays never alter ownership, expiry or refunds. */
  recordVerified(input: VerifiedPayment) {
    const payment = verifiedPaymentSchema.parse(input);
    return this.stores.runTransaction(async (reader, writer) => {
      const existing = await reader.purchases.get(payment);
      if (existing) {
        if (
          existing.uid !== payment.uid ||
          existing.orderId !== payment.orderId ||
          !sameOffer(existing, payment) ||
          existing.paidAt.toMillis() !== payment.paidAt
        ) {
          throw new Error("Payment conflicts with an existing purchase");
        }
        return { created: false, purchase: toPurchase(existing) };
      }
      const record = settledPurchase(payment);
      writer.purchases.create(record);
      return { created: true, purchase: toPurchase(record) };
    });
  }

  /** A refund received before settlement must be retried by the event handler. */
  recordFullRefund(key: PaymentKey, refundedAt: number) {
    if (!isUnixMillis(refundedAt))
      throw new RangeError("Invalid refund timestamp");
    return this.stores.runTransaction(async (reader, writer) => {
      const record = await reader.purchases.get(key);
      if (!record) throw new Error("Payment has not been recorded yet");
      if (record.refundedAt) return toPurchase(record);
      const timestamp = Timestamp.fromMillis(refundedAt);
      writer.purchases.refund(record, timestamp);
      return toPurchase({ ...record, refundedAt: timestamp });
    });
  }

  /** Per-account history, with internal order and payment references omitted. */
  async list(uid: string): Promise<Purchase[]> {
    const records = await this.stores.reader.purchases.list(uid);
    return records
      .map(toPurchase)
      .sort((a, b) => b.paidAt - a.paidAt || a.id.localeCompare(b.id));
  }

  async activePremium(uid: string, bankId: string): Promise<Purchase | null> {
    const [latest] = await this.activePremiums(uid, bankId);
    return latest ?? null;
  }

  /** The latest current, unrefunded purchase of each bank, or only of `bankId`. Ordered by bank. */
  async activePremiums(uid: string, bankId?: string): Promise<Purchase[]> {
    const records = await this.stores.reader.purchases.list(uid);
    const now = this.clock();
    const latest = new Map<string, PurchaseDocument>();
    for (const record of records) {
      if ((bankId !== undefined && record.bankId !== bankId) || !eligible(record, now))
        continue;
      const other = latest.get(record.bankId);
      if (!other || record.expiresAt.toMillis() > other.expiresAt.toMillis())
        latest.set(record.bankId, record);
    }
    return [...latest.values()]
      .sort((a, b) => a.bankId.localeCompare(b.bankId))
      .map(toPurchase);
  }
}
