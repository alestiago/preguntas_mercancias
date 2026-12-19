import { hashParts } from "@repasar/ts-kit/node";
import { Timestamp, type Firestore } from "firebase-admin/firestore";
import { z } from "zod";
import { FirestoreReader, FirestoreWriter } from "./firestore.ts";
import {
  bankIdSchema,
  purchaseIdSchema,
  referenceSchema,
  uidSchema,
} from "./ids.ts";

export const paymentKeySchema = z.strictObject({
  provider: z.enum(["stripe", "app_store", "play_store"]),
  paymentRef: referenceSchema,
});

export const offerSchema = z.strictObject({
  bankId: bankIdSchema,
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
/** What was sold and for how much. */
export type Offer = z.infer<typeof offerSchema>;
export type PurchaseDocument = z.infer<typeof purchaseSchema>;
export type VerifiedPayment = z.infer<typeof verifiedPaymentSchema>;

// The same payment must resolve to one document even if the owner changes.
// References are provider data and can contain Firestore path separators.
export function purchaseId({ provider, paymentRef }: PaymentKey): string {
  const identity = paymentKeySchema.parse({ provider, paymentRef });
  return hashParts(identity.provider, identity.paymentRef);
}

function parsePurchase(id: string, data: unknown) {
  const record = purchaseSchema.parse(data);
  if (purchaseId(record) !== id)
    throw new Error("Purchase identity does not match document ID");
  return record;
}

function purchaseRef(db: Firestore, id: string) {
  return db.collection("purchases").doc(purchaseIdSchema.parse(id));
}

export class PurchaseReader extends FirestoreReader {
  async get(key: PaymentKey): Promise<PurchaseDocument | null> {
    return this.getById(purchaseId(key));
  }

  async getById(id: string): Promise<PurchaseDocument | null> {
    const snapshot = await this.getDocument(purchaseRef(this.db, id));
    return snapshot.exists ? parsePurchase(snapshot.id, snapshot.data()) : null;
  }

  async list(uid: string): Promise<PurchaseDocument[]> {
    const result = await this.getQuery(
      this.db.collection("purchases").where("uid", "==", uidSchema.parse(uid)),
    );
    return result.docs.map((doc) => parsePurchase(doc.id, doc.data()));
  }
}

export class PurchaseWriter extends FirestoreWriter {
  create(record: PurchaseDocument) {
    const purchase = purchaseSchema.parse(record);
    this.tx.create(purchaseRef(this.db, purchaseId(purchase)), purchase);
  }

  setOwner(record: PurchaseDocument, uid: string | null) {
    this.tx.update(purchaseRef(this.db, purchaseId(record)), {
      uid: uidSchema.nullable().parse(uid),
    });
  }

  // Update just the refund marker. There is deliberately no general overwrite.
  refund(record: PurchaseDocument, refundedAt: Timestamp) {
    const purchase = purchaseSchema.parse({ ...record, refundedAt });
    this.tx.update(purchaseRef(this.db, purchaseId(purchase)), {
      refundedAt: purchase.refundedAt,
    });
  }
}
