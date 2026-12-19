import { hashParts, sha256Hex } from "@repasar/ts-kit/node";
import { Timestamp, type Firestore } from "firebase-admin/firestore";
import { z } from "zod";
import { FirestoreReader, FirestoreWriter } from "./firestore.ts";
import {
  purchaseIdSchema,
  referenceSchema,
  sha256HexSchema,
  uidSchema,
} from "./ids.ts";
import { offerSchema } from "./purchases.ts";

const orderIdSchema = sha256HexSchema;

/**
 * The order for one purchase request: the same on retries, and scoped to the
 * account, so another account's request ID names another order.
 */
export function orderId({ uid, requestId }: { uid: string; requestId: string }) {
  return hashParts(uidSchema.parse(uid), requestId);
}

export const newOrderSchema = offerSchema.extend({
  id: orderIdSchema,
  uid: uidSchema,
});
export const orderSchema = newOrderSchema
  .extend({
    uid: uidSchema.nullable(),
    createdAt: z.instanceof(Timestamp),
    checkoutRef: referenceSchema.nullable(),
    purchaseId: purchaseIdSchema.nullable(),
    status: z.enum(["pending", "paid"]),
  })
  .refine(
    (order) =>
      order.status === "paid"
        ? order.checkoutRef !== null && order.purchaseId !== null
        : order.purchaseId === null,
    "Inconsistent order status",
  );

export const settlementSchema = offerSchema.extend({
  orderId: orderIdSchema,
  checkoutRef: referenceSchema,
  paymentRef: referenceSchema,
  paidAt: z.int().positive(),
});

export type OrderDocument = z.infer<typeof orderSchema>;
export type NewOrder = z.infer<typeof newOrderSchema>;
export type Settlement = z.infer<typeof settlementSchema>;

function orderRef(db: Firestore, id: string) {
  return db.collection("orders").doc(orderIdSchema.parse(id));
}

// A deterministic reservation prevents two orders claiming a Checkout Session.
function checkoutRef(db: Firestore, reference: string) {
  const id = sha256Hex(referenceSchema.parse(reference));
  return db.collection("checkoutRefs").doc(id);
}
const reservationSchema = z.strictObject({ orderId: orderIdSchema });

function parseOrder(id: string, data: unknown) {
  const order = orderSchema.parse(data);
  if (order.id !== id)
    throw new Error("Order identity does not match document ID");
  return order;
}

export class OrderReader extends FirestoreReader {
  async get(id: string) {
    const snapshot = await this.getDocument(orderRef(this.db, id));
    return snapshot.exists ? parseOrder(snapshot.id, snapshot.data()) : null;
  }

  async byCheckout(reference: string) {
    const snapshot = await this.getDocument(checkoutRef(this.db, reference));
    if (!snapshot.exists) return null;
    const { orderId } = reservationSchema.parse(snapshot.data());
    const order = await this.get(orderId);
    if (!order || order.checkoutRef !== reference)
      throw new Error("Invalid checkout reservation");
    return order;
  }

  async list(uid: string) {
    const result = await this.getQuery(
      this.db.collection("orders").where("uid", "==", uidSchema.parse(uid)),
    );
    return result.docs.map((doc) => parseOrder(doc.id, doc.data()));
  }
}

export class OrderWriter extends FirestoreWriter {
  create(order: OrderDocument) {
    this.tx.create(orderRef(this.db, order.id), orderSchema.parse(order));
  }

  attach(order: OrderDocument, reference: string) {
    const data = orderSchema.parse({ ...order, checkoutRef: reference });
    this.tx.create(
      checkoutRef(this.db, reference),
      reservationSchema.parse({ orderId: order.id }),
    );
    this.tx.update(orderRef(this.db, order.id), {
      checkoutRef: data.checkoutRef,
    });
  }

  markPaid(order: OrderDocument, purchaseId: string) {
    const data = orderSchema.parse({ ...order, status: "paid", purchaseId });
    this.tx.update(orderRef(this.db, order.id), {
      status: data.status,
      purchaseId: data.purchaseId,
    });
  }

  detach(id: string) {
    this.tx.update(orderRef(this.db, id), { uid: null });
  }
}
