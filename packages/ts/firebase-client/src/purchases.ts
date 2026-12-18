import { createHash } from "node:crypto";
import {
  Timestamp,
  type Firestore,
  type Transaction,
} from "firebase-admin/firestore";
import { z } from "zod";
import { uidSchema } from "./schemas.ts";

export const referenceSchema = z
  .string()
  .min(1)
  .max(512)
  .regex(/^[!-~]+$/);
export const paymentKeySchema = z.strictObject({
  provider: z.enum(["stripe", "app_store", "play_store"]),
  paymentRef: referenceSchema,
});

export const purchaseIdSchema = z.string().regex(/^[a-f0-9]{64}$/);
export const offerSchema = z.strictObject({
  bankId: z
    .string()
    .min(1)
    .max(128)
    .regex(/^[a-z0-9_-]+$/),
  productId: z.literal("premium"),
  amountMinor: z.int().nonnegative(),
  currency: z.string().regex(/^[A-Z]{3}$/),
});

const paymentFields = paymentKeySchema.extend({
  orderId: referenceSchema.nullable(),
  ...offerSchema.shape,
});

// Only trusted server code may supply these fields after verifying settlement.
export const verifiedPaymentSchema = paymentFields.extend({
  uid: uidSchema,
  paidAt: z.int().positive(),
});

export const purchaseSchema = paymentFields
  .extend({
    // Account deletion may detach a payment without losing its original term.
    uid: uidSchema.nullable(),
    paidAt: z.instanceof(Timestamp),
    expiresAt: z.instanceof(Timestamp),
    refundedAt: z.instanceof(Timestamp).nullable(),
  })
  .refine(
    (record) => record.expiresAt.toMillis() > record.paidAt.toMillis(),
    "Invalid purchase term",
  )
  .refine(
    (record) =>
      !record.refundedAt ||
      record.refundedAt.toMillis() >= record.paidAt.toMillis(),
    "Refund before payment",
  );

export type PaymentKey = z.infer<typeof paymentKeySchema>;
export type PurchaseDocument = z.infer<typeof purchaseSchema>;
export type VerifiedPayment = z.infer<typeof verifiedPaymentSchema>;

// The same payment must resolve to one document even if the owner changes.
// References are provider data and can contain Firestore path separators.
export function purchaseId({ provider, paymentRef }: PaymentKey): string {
  const identity = paymentKeySchema.parse({ provider, paymentRef });
  return createHash("sha256")
    .update(JSON.stringify([identity.provider, identity.paymentRef]))
    .digest("hex");
}

function parsePurchase(id: string, data: unknown) {
  const record = purchaseSchema.parse(data);
  if (purchaseId(record) !== id)
    throw new Error("Purchase identity does not match document ID");
  return record;
}

export class PurchaseReader {
  private readonly db: Firestore;
  private readonly transaction?: Transaction;

  constructor(db: Firestore, transaction?: Transaction) {
    this.db = db;
    this.transaction = transaction;
  }

  async get(key: PaymentKey): Promise<PurchaseDocument | null> {
    return this.getById(purchaseId(key));
  }

  async getById(id: string): Promise<PurchaseDocument | null> {
    const ref = this.db.collection("purchases").doc(purchaseIdSchema.parse(id));
    const snapshot = await (this.transaction?.get(ref) ?? ref.get());
    return snapshot.exists ? parsePurchase(snapshot.id, snapshot.data()) : null;
  }

  async list(uid: string): Promise<PurchaseDocument[]> {
    const query = this.db
      .collection("purchases")
      .where("uid", "==", uidSchema.parse(uid));
    const result = await (this.transaction?.get(query) ?? query.get());
    return result.docs.map((doc) => parsePurchase(doc.id, doc.data()));
  }
}

export class PurchaseWriter {
  private readonly db: Firestore;
  private readonly transaction: Transaction;

  constructor(db: Firestore, transaction: Transaction) {
    this.db = db;
    this.transaction = transaction;
  }

  create(record: PurchaseDocument) {
    const purchase = purchaseSchema.parse(record);
    this.transaction.create(
      this.db.collection("purchases").doc(purchaseId(purchase)),
      purchase,
    );
  }

  setOwner(record: PurchaseDocument, uid: string | null) {
    this.transaction.update(
      this.db.collection("purchases").doc(purchaseId(record)),
      {
        uid: uidSchema.nullable().parse(uid),
      },
    );
  }

  // Update just the refund marker. There is deliberately no general overwrite.
  refund(record: PurchaseDocument, refundedAt: Timestamp) {
    const purchase = purchaseSchema.parse({ ...record, refundedAt });
    this.transaction.update(
      this.db.collection("purchases").doc(purchaseId(purchase)),
      { refundedAt: purchase.refundedAt },
    );
  }
}

export function purchaseStores(db: Firestore) {
  return {
    reader: new PurchaseReader(db),
    runTransaction<T>(
      fn: (reader: PurchaseReader, writer: PurchaseWriter) => Promise<T>,
    ) {
      return db.runTransaction((tx) =>
        fn(new PurchaseReader(db, tx), new PurchaseWriter(db, tx)),
      );
    },
  };
}

export type PurchaseStores = ReturnType<typeof purchaseStores>;
