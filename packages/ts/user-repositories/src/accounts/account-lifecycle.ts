import { uidSchema, type Stores } from "@repasar/firebase-client";
import { unique, type Clock } from "@repasar/ts-kit";
import type { AuthClient } from "../clients.ts";
import { overlaps, transferable } from "../premium.ts";
import { StoreRepository } from "../store-repository.ts";

export type TransferResult =
  | "transferred"
  | "already-owned"
  /** The recipient already holds a current grant for the bank. Nothing changed. */
  | "review"
  | "ineligible";

/** Moves purchases between verified accounts and deletes accounts. */
export class AccountLifecycleRepository extends StoreRepository {
  private readonly auth: AuthClient;

  constructor(stores: Stores, auth: AuthClient, clock?: Clock) {
    super(stores, clock);
    this.auth = auth;
  }

  /** Trusted callers must first verify both identities and explicit transfer consent. */
  transferVerified(
    id: string,
    fromUid: string,
    toUid: string,
  ): Promise<TransferResult> {
    uidSchema.parse(fromUid);
    uidSchema.parse(toUid);
    if (fromUid === toUid) throw new Error("Expected distinct owners");
    return this.stores.runTransaction(async (reader, writer) => {
      const purchase = await reader.purchases.getById(id);
      const now = this.clock();
      if (!purchase || !transferable(purchase, now)) return "ineligible";
      if (purchase.uid === toUid) return "already-owned";
      if (purchase.uid !== fromUid) return "ineligible";
      if (await overlaps(reader, toUid, purchase, now)) return "review";
      writer.purchases.setOwner(purchase, toUid);
      writer.recoveryCodes.delete(id);
      return "transferred";
    });
  }

  /**
   * Deletes the account after the caller verified a fresh sign-in. Orders and
   * purchases stay, detached, so the payment record survives.
   */
  async deleteAccount(uid: string) {
    uidSchema.parse(uid);
    // Stop new sign-ins before unlinking financial records. Never re-enable a
    // partially deleted account.
    await this.auth.updateUser(uid, { disabled: true });
    await this.detach(uid);
    await this.auth.deleteUser(uid);
  }

  private detach(uid: string) {
    return this.stores.runTransaction(async (reader, writer) => {
      const [devices, orders, purchases, codes] = await Promise.all([
        reader.accountSessions.devices(uid),
        reader.orders.list(uid),
        reader.purchases.list(uid),
        reader.recoveryCodes.forAccount(uid),
      ]);
      // Every slot document belongs to a product with at least one device.
      writer.accountSessions.clear(
        uid,
        unique(devices.map((device) => device.bankId)),
        devices.map((device) => device.key),
      );
      for (const order of orders) writer.orders.detach(order.id);
      for (const purchase of purchases)
        writer.purchases.setOwner(purchase, null);
      for (const id of codes) writer.recoveryCodes.delete(id);
    });
  }
}
