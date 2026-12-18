import type { Firestore, Transaction } from "firebase-admin/firestore";
import {
  AccountSessionReader,
  AccountSessionWriter,
} from "./account-sessions.ts";
import { OrderReader, OrderWriter } from "./orders.ts";
import { PurchaseReader, PurchaseWriter } from "./purchases.ts";
import { RecoveryCodeReader, RecoveryCodeWriter } from "./recovery-codes.ts";

function readers(db: Firestore, tx?: Transaction) {
  return {
    accountSessions: new AccountSessionReader(db, tx),
    orders: new OrderReader(db, tx),
    purchases: new PurchaseReader(db, tx),
    recoveryCodes: new RecoveryCodeReader(db, tx),
  };
}
function writers(db: Firestore, tx: Transaction) {
  return {
    accountSessions: new AccountSessionWriter(db, tx),
    orders: new OrderWriter(db, tx),
    purchases: new PurchaseWriter(db, tx),
    recoveryCodes: new RecoveryCodeWriter(db, tx),
  };
}
export type StoreReaders = ReturnType<typeof readers>;
export type StoreWriters = ReturnType<typeof writers>;

/**
 * Every collection, read outside a transaction through `reader`, at one
 * snapshot through `read`, or changed atomically through `runTransaction`.
 * One transaction can span collections without nesting Firestore transactions.
 */
export function stores(db: Firestore) {
  return {
    reader: readers(db),
    read<T>(fn: (reader: StoreReaders) => Promise<T>) {
      return db.runTransaction((tx) => fn(readers(db, tx)), {
        readOnly: true,
      });
    },
    runTransaction<T>(
      fn: (reader: StoreReaders, writer: StoreWriters) => Promise<T>,
    ) {
      return db.runTransaction((tx) => fn(readers(db, tx), writers(db, tx)));
    },
  };
}
export type Stores = ReturnType<typeof stores>;
