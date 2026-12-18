import { Timestamp, type Firestore } from "firebase-admin/firestore";
import { z } from "zod";
import { FirestoreReader, FirestoreWriter } from "./firestore.ts";
import {
  bankIdSchema,
  documentIdSchema,
  sha256HexSchema,
  uidSchema,
} from "./ids.ts";
import { accountSessionLimit } from "./limits.ts";

export const deviceKeySchema = documentIdSchema;
const timestamp = z.instanceof(Timestamp);

export const deviceInfoSchema = z.strictObject({
  name: z.string().trim().min(1).max(128),
  kind: z.enum(["laptop", "phone", "tablet", "desktop"]),
  platform: z.string().trim().min(1).max(128),
});

export const deviceSchema = deviceInfoSchema
  .extend({
    // The product whose sessions this device counts against (ADR 0014).
    bankId: bankIdSchema,
    firstSeenAt: timestamp,
    lastActiveAt: timestamp,
    endedAt: timestamp.optional(),
    endedBy: z.enum(["closed", "revoked"]).nullable(),
  })
  .refine(
    (value) => value.firstSeenAt.toMillis() <= value.lastActiveAt.toMillis(),
    {
      message: "Last activity must follow first use",
    },
  );

export const accountSessionSchema = z.strictObject({
  deviceKey: deviceKeySchema,
  // A generation identifier, never a bearer token.
  id: z.uuid(),
  expiresAt: timestamp,
  credentialHash: sha256HexSchema.optional(),
  authenticatedAt: timestamp.optional(),
});

export const slotsSchema = z.strictObject({
  sessions: z
    .array(accountSessionSchema)
    .max(accountSessionLimit)
    .refine(
      (values) =>
        new Set(values.map((value) => value.deviceKey)).size ===
          values.length &&
        new Set(values.map((value) => value.id)).size === values.length,
      "Duplicate session or device",
    ),
});

export type DeviceInfo = z.infer<typeof deviceInfoSchema>;
export type DeviceDocument = z.infer<typeof deviceSchema>;
export type AccountSession = z.infer<typeof accountSessionSchema>;

// `users/{uid}/devices/{key}` holds every product's devices, each tagged with
// its `bankId`. Each product has its own slots in `users/{uid}/sessionState/{bankId}`.
function account(db: Firestore, uid: string) {
  return db.collection("users").doc(uidSchema.parse(uid));
}
function deviceRef(db: Firestore, uid: string, key: string) {
  return account(db, uid).collection("devices").doc(deviceKeySchema.parse(key));
}
function slotsRef(db: Firestore, uid: string, bankId: string) {
  return account(db, uid)
    .collection("sessionState")
    .doc(bankIdSchema.parse(bankId));
}

export class AccountSessionReader extends FirestoreReader {
  async device(uid: string, key: string): Promise<DeviceDocument | null> {
    const snapshot = await this.getDocument(deviceRef(this.db, uid, key));
    return snapshot.exists ? deviceSchema.parse(snapshot.data()) : null;
  }

  /** Every product's devices. */
  async devices(uid: string) {
    const result = await this.getQuery(
      account(this.db, uid).collection("devices"),
    );
    return result.docs.map((doc) => ({
      key: deviceKeySchema.parse(doc.id),
      ...deviceSchema.parse(doc.data()),
    }));
  }

  /** Every stored slot of one product, including expired ones. */
  async sessions(uid: string, bankId: string): Promise<AccountSession[]> {
    const snapshot = await this.getDocument(slotsRef(this.db, uid, bankId));
    return snapshot.exists ? slotsSchema.parse(snapshot.data()).sessions : [];
  }
}

// The device and slot index must commit together, so writes exist only inside a transaction.
export class AccountSessionWriter extends FirestoreWriter {
  setDevice(uid: string, key: string, data: DeviceDocument) {
    this.tx.set(deviceRef(this.db, uid, key), deviceSchema.parse(data));
  }

  setSessions(uid: string, bankId: string, sessions: AccountSession[]) {
    this.tx.set(
      slotsRef(this.db, uid, bankId),
      slotsSchema.parse({ sessions }),
    );
  }

  /** Remove the given products' slots and the given devices' history. */
  clear(uid: string, bankIds: string[], keys: string[]) {
    for (const bankId of bankIds)
      this.tx.delete(slotsRef(this.db, uid, bankId));
    for (const key of keys) this.tx.delete(deviceRef(this.db, uid, key));
  }
}
