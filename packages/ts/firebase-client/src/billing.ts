import type { Firestore, Transaction } from "firebase-admin/firestore";
import { OrderReader, OrderWriter } from "./orders.ts";
import { PurchaseReader, PurchaseWriter } from "./purchases.ts";
import { RecoveryCodeReader, RecoveryCodeWriter } from "./recovery-codes.ts";
import { SessionDeviceReader, SessionDeviceWriter } from "./session-devices.ts";

function readers(db: Firestore, tx?: Transaction) {
  return {
    orders: new OrderReader(db, tx),
    purchases: new PurchaseReader(db, tx),
    recoveryCodes: new RecoveryCodeReader(db, tx),
    devices: new SessionDeviceReader(db, tx),
  };
}
function writers(db: Firestore, tx: Transaction) {
  return {
    orders: new OrderWriter(db, tx),
    purchases: new PurchaseWriter(db, tx),
    recoveryCodes: new RecoveryCodeWriter(db, tx),
    devices: new SessionDeviceWriter(db, tx),
  };
}
export type BillingReaders = ReturnType<typeof readers>;
export type BillingWriters = ReturnType<typeof writers>;

// Coordinate changes across stores without nesting Firestore transactions.
export function billingStores(db: Firestore) {
  return {
    reader: readers(db),
    runTransaction<T>(
      fn: (reader: BillingReaders, writer: BillingWriters) => Promise<T>,
    ) {
      return db.runTransaction((tx) => fn(readers(db, tx), writers(db, tx)));
    },
  };
}
export type BillingStores = ReturnType<typeof billingStores>;
