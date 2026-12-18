import {
  Timestamp,
  purchaseId,
  verifiedPaymentSchema,
  type PaymentKey,
  type PurchaseDocument,
  type PurchaseStores,
  type VerifiedPayment,
} from "@repasar/firebase-client";

const premiumDuration = 365 * 24 * 60 * 60 * 1000;

export function settledPurchase(
  payment: Omit<VerifiedPayment, "uid"> & { uid: string | null },
): PurchaseDocument {
  return {
    ...payment,
    paidAt: Timestamp.fromMillis(payment.paidAt),
    expiresAt: Timestamp.fromMillis(payment.paidAt + premiumDuration),
    refundedAt: null,
  };
}

export function eligible(record: PurchaseDocument, now: number) {
  return (
    record.refundedAt === null &&
    record.paidAt.toMillis() <= now &&
    now < record.expiresAt.toMillis()
  );
}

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

function summary(record: PurchaseDocument): Purchase {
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

export class PurchasesRepository {
  private readonly stores: PurchaseStores;
  private readonly clock: () => number;

  constructor(stores: PurchaseStores, clock: () => number = Date.now) {
    this.stores = stores;
    this.clock = clock;
  }

  /** Record an already verified payment. Replays never alter ownership, expiry or refunds. */
  recordVerified(input: VerifiedPayment) {
    const payment = verifiedPaymentSchema.parse(input);
    return this.stores.runTransaction(async (reader, writer) => {
      const existing = await reader.get(payment);
      if (existing) {
        if (
          existing.uid !== payment.uid ||
          existing.orderId !== payment.orderId ||
          existing.bankId !== payment.bankId ||
          existing.productId !== payment.productId ||
          existing.amountMinor !== payment.amountMinor ||
          existing.currency !== payment.currency ||
          existing.paidAt.toMillis() !== payment.paidAt
        ) {
          throw new Error("Payment conflicts with an existing purchase");
        }
        return { created: false, purchase: summary(existing) };
      }
      const record = settledPurchase(payment);
      writer.create(record);
      return { created: true, purchase: summary(record) };
    });
  }

  /** A refund received before settlement must be retried by the event handler. */
  recordFullRefund(key: PaymentKey, refundedAt: number) {
    if (!Number.isSafeInteger(refundedAt))
      throw new RangeError("Invalid refund timestamp");
    return this.stores.runTransaction(async (reader, writer) => {
      const record = await reader.get(key);
      if (!record) throw new Error("Payment has not been recorded yet");
      if (record.refundedAt) return summary(record);
      const timestamp = Timestamp.fromMillis(refundedAt);
      writer.refund(record, timestamp);
      return summary({ ...record, refundedAt: timestamp });
    });
  }

  /** Per-account history, with internal order and payment references omitted. */
  async list(uid: string): Promise<Purchase[]> {
    const records = await this.stores.reader.list(uid);
    return records
      .map(summary)
      .sort((a, b) => b.paidAt - a.paidAt || a.id.localeCompare(b.id));
  }

  async activePremium(uid: string, bankId: string): Promise<Purchase | null> {
    const records = await this.stores.reader.list(uid);
    const now = this.clock();
    const [latest] = records
      .filter(
        (record) =>
          record.bankId === bankId &&
          record.productId === "premium" &&
          eligible(record, now),
      )
      .sort((a, b) => b.expiresAt.toMillis() - a.expiresAt.toMillis());
    return latest ? summary(latest) : null;
  }
}
