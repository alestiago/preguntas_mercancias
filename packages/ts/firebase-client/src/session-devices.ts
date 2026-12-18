import type { Firestore, Transaction } from "firebase-admin/firestore";
import {
  deviceKeySchema,
  deviceSchema,
  slotsSchema,
  uidSchema,
  type DeviceDocument,
  type Session,
} from "./schemas.ts";

function account(db: Firestore, uid: string) {
  return db.collection("users").doc(uidSchema.parse(uid));
}
function device(db: Firestore, uid: string, key: string) {
  return account(db, uid).collection("devices").doc(deviceKeySchema.parse(key));
}
function slots(db: Firestore, uid: string) {
  return account(db, uid).collection("sessionState").doc("current");
}

export class SessionDeviceReader {
  private db: Firestore;
  private transaction?: Transaction;
  constructor(db: Firestore, transaction?: Transaction) {
    this.db = db;
    this.transaction = transaction;
  }

  async get(uid: string, key: string): Promise<DeviceDocument | null> {
    const ref = device(this.db, uid, key);
    const snapshot = await (this.transaction?.get(ref) ?? ref.get());
    return snapshot.exists ? deviceSchema.parse(snapshot.data()) : null;
  }

  async list(uid: string) {
    const query = account(this.db, uid).collection("devices");
    const result = await (this.transaction?.get(query) ?? query.get());
    return result.docs.map((doc) => ({
      key: deviceKeySchema.parse(doc.id),
      ...deviceSchema.parse(doc.data()),
    }));
  }

  async sessions(uid: string): Promise<Session[]> {
    const ref = slots(this.db, uid);
    const snapshot = await (this.transaction?.get(ref) ?? ref.get());
    return snapshot.exists ? slotsSchema.parse(snapshot.data()).sessions : [];
  }
}

// The device and slot index must commit together. Only expose writes inside a transaction.
export class SessionDeviceWriter {
  private db: Firestore;
  private transaction: Transaction;
  constructor(db: Firestore, transaction: Transaction) {
    this.db = db;
    this.transaction = transaction;
  }

  set(uid: string, key: string, data: DeviceDocument) {
    this.transaction.set(device(this.db, uid, key), deviceSchema.parse(data));
  }

  clear(uid: string, keys: string[]) {
    this.transaction.delete(slots(this.db, uid));
    for (const key of keys) this.transaction.delete(device(this.db, uid, key));
  }

  setSessions(uid: string, sessions: Session[]) {
    this.transaction.set(slots(this.db, uid), slotsSchema.parse({ sessions }));
  }
}

export function sessionDeviceStores(db: Firestore) {
  return {
    reader: new SessionDeviceReader(db),
    read<T>(fn: (reader: SessionDeviceReader) => Promise<T>) {
      return db.runTransaction((tx) => fn(new SessionDeviceReader(db, tx)), {
        readOnly: true,
      });
    },
    runTransaction<T>(
      fn: (
        reader: SessionDeviceReader,
        writer: SessionDeviceWriter,
      ) => Promise<T>,
    ) {
      return db.runTransaction((tx) =>
        fn(new SessionDeviceReader(db, tx), new SessionDeviceWriter(db, tx)),
      );
    },
  };
}

export type SessionDeviceStores = ReturnType<typeof sessionDeviceStores>;
