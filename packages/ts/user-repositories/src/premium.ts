import {
  Timestamp,
  type Offer,
  type PurchaseDocument,
  type StoreReaders,
  type VerifiedPayment,
} from "@repasar/firebase-client";
import { day } from "@repasar/ts-kit";

// Premium rules shared by billing, recovery and account transfers.

/** The only product on sale. */
export const premiumProductId = "premium";

/** Premium is paid once and lasts this many days, with no renewal. */
export const premiumDays = 365;
export const premiumDuration = premiumDays * day;

/** Whether both sold the same product of the same bank at the same price. */
export function sameOffer(a: Offer, b: Offer) {
  return (
    a.bankId === b.bankId &&
    a.productId === b.productId &&
    a.currency === b.currency &&
    a.amountMinor === b.amountMinor
  );
}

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

/** Paid, unrefunded and within its term at `now`. */
export function eligible(record: PurchaseDocument, now: number) {
  return (
    record.refundedAt === null &&
    record.paidAt.toMillis() <= now &&
    now < record.expiresAt.toMillis()
  );
}

/**
 * Eligible and paid on the web, where a receipt proves it. Only these move
 * between accounts, by recovery or by transfer.
 */
export function transferable(purchase: PurchaseDocument, now: number) {
  return purchase.provider === "stripe" && eligible(purchase, now);
}

/** Whether `targetUid` already holds a current grant for the same bank and product. */
export async function overlaps(
  reader: StoreReaders,
  targetUid: string,
  purchase: PurchaseDocument,
  now: number,
) {
  const purchases = await reader.purchases.list(targetUid);
  return purchases.some(
    (other) =>
      other.bankId === purchase.bankId &&
      other.productId === purchase.productId &&
      eligible(other, now),
  );
}
