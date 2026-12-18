import {
  Timestamp,
  type Firestore,
  type Transaction,
} from "firebase-admin/firestore";
import { z } from "zod";
import { purchaseIdSchema } from "./purchases.ts";
import { uidSchema } from "./schemas.ts";

export const recoveryAttemptLimit = 5;
export const recoveryCodeSchema = z
  .strictObject({
    purchaseId: purchaseIdSchema,
    requestId: z.uuid().optional(),
    ownerUid: uidSchema.nullable(),
    targetUid: uidSchema,
    codeHash: z.string().regex(/^[a-f0-9]{64}$/),
    issuedAt: z.instanceof(Timestamp),
    expiresAt: z.instanceof(Timestamp),
    attempts: z.int().min(0).max(recoveryAttemptLimit),
    usedAt: z.instanceof(Timestamp).nullable(),
  })
  .refine(
    (code) =>
      code.ownerUid !== code.targetUid &&
      code.issuedAt.toMillis() < code.expiresAt.toMillis() &&
      (!code.usedAt ||
        (code.usedAt.toMillis() >= code.issuedAt.toMillis() &&
          code.usedAt.toMillis() < code.expiresAt.toMillis())),
    "Invalid recovery window or recipient",
  );
export type RecoveryCodeDocument = z.infer<typeof recoveryCodeSchema>;

// One challenge per purchase. Reissuing replaces the previous hash.
function codeRef(db: Firestore, id: string) {
  return db.collection("recoveryCodes").doc(purchaseIdSchema.parse(id));
}

export class RecoveryCodeReader {
  private readonly db: Firestore;
  private readonly tx?: Transaction;
  constructor(db: Firestore, tx?: Transaction) {
    this.db = db;
    this.tx = tx;
  }

  async get(id: string) {
    const ref = codeRef(this.db, id);
    const snapshot = await (this.tx?.get(ref) ?? ref.get());
    if (!snapshot.exists) return null;
    const code = recoveryCodeSchema.parse(snapshot.data());
    if (code.purchaseId !== id) throw new Error("Recovery purchase mismatch");
    return code;
  }

  async byRequest(requestId: string) {
    const query = this.db
      .collection("recoveryCodes")
      .where("requestId", "==", z.uuid().parse(requestId))
      .limit(1);
    const [doc] = (await (this.tx?.get(query) ?? query.get())).docs;
    if (!doc) return null;
    const record = recoveryCodeSchema.parse(doc.data());
    if (record.purchaseId !== doc.id)
      throw new Error("Recovery purchase mismatch");
    return record;
  }

  async forAccount(uid: string) {
    const ids = new Set<string>();
    for (const field of ["ownerUid", "targetUid"]) {
      const query = this.db
        .collection("recoveryCodes")
        .where(field, "==", uidSchema.parse(uid));
      const result = await (this.tx?.get(query) ?? query.get());
      for (const doc of result.docs) ids.add(purchaseIdSchema.parse(doc.id));
    }
    return ids;
  }
}

export class RecoveryCodeWriter {
  private readonly db: Firestore;
  private readonly tx: Transaction;
  constructor(db: Firestore, tx: Transaction) {
    this.db = db;
    this.tx = tx;
  }

  set(code: RecoveryCodeDocument) {
    this.tx.set(
      codeRef(this.db, code.purchaseId),
      recoveryCodeSchema.parse(code),
    );
  }

  delete(id: string) {
    this.tx.delete(codeRef(this.db, id));
  }
}
