import {
  uidSchema,
  type BillingReaders,
  type BillingStores,
  type PurchaseDocument,
} from "@repasar/firebase-client";
import { eligible } from "./purchases.ts";

export async function overlaps(
  reader: BillingReaders,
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

export class AccountLifecycleRepository {
  private readonly stores: BillingStores;
  private readonly clock: () => number;
  constructor(stores: BillingStores, clock: () => number = Date.now) {
    this.stores = stores;
    this.clock = clock;
  }

  /** Trusted callers must first verify both identities and explicit transfer consent. */
  transferVerified(id: string, fromUid: string, toUid: string) {
    uidSchema.parse(fromUid);
    uidSchema.parse(toUid);
    if (fromUid === toUid) throw new Error("Expected distinct owners");
    return this.stores.runTransaction(async (reader, writer) => {
      const purchase = await reader.purchases.getById(id);
      const now = this.clock();
      if (
        !purchase ||
        purchase.provider !== "stripe" ||
        !eligible(purchase, now)
      )
        return "ineligible" as const;
      if (purchase.uid === toUid) return "already-owned" as const;
      if (purchase.uid !== fromUid) return "ineligible" as const;
      if (await overlaps(reader, toUid, purchase, now))
        return "review" as const;
      writer.purchases.setOwner(purchase, toUid);
      writer.recoveryCodes.delete(id);
      return "transferred" as const;
    });
  }

  /** Firestore phase only. The caller must block new account activity before cleanup. */
  detachAccount(uid: string) {
    uidSchema.parse(uid);
    return this.stores.runTransaction(async (reader, writer) => {
      const [devices, orders, purchases, codes] = await Promise.all([
        reader.devices.list(uid),
        reader.orders.list(uid),
        reader.purchases.list(uid),
        reader.recoveryCodes.forAccount(uid),
      ]);
      writer.devices.clear(
        uid,
        devices.map((device) => device.key),
      );
      for (const order of orders) writer.orders.detach(order.id);
      for (const purchase of purchases)
        writer.purchases.setOwner(purchase, null);
      for (const id of codes) writer.recoveryCodes.delete(id);
    });
  }
}
