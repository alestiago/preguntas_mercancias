import {
  Timestamp,
  type PurchaseDocument,
  type StoreReaders,
  type VerifiedPayment,
} from "@repasar/firebase-client";

// Premium rules shared by purchases, recovery and account transfers.
export const premiumDuration = 365 * 24 * 60 * 60 * 1000;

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
