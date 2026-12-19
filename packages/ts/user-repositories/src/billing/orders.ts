import {
  Timestamp,
  newOrderSchema,
  purchaseId,
  settlementSchema,
  type NewOrder,
  type OrderDocument,
  type Settlement,
} from "@repasar/firebase-client";
import { sameOffer, settledPurchase } from "../premium.ts";
import { StoreRepository } from "../store-repository.ts";

/** Web orders, from checkout to settlement. */
export class OrdersRepository extends StoreRepository {
  /** Creates the order, or returns it for a retry. Derive the ID with `orderId`. */
  create(input: NewOrder): Promise<OrderDocument> {
    const order = newOrderSchema.parse(input);
    return this.stores.runTransaction(async (reader, writer) => {
      const existing = await reader.orders.get(order.id);
      if (existing) {
        if (existing.uid !== order.uid || !sameOffer(existing, order))
          throw new Error("Order conflict");
        return existing;
      }
      const pending: OrderDocument = {
        ...order,
        createdAt: Timestamp.fromMillis(this.clock()),
        status: "pending",
        checkoutRef: null,
        purchaseId: null,
      };
      writer.orders.create(pending);
      return pending;
    });
  }

  attachCheckout(id: string, checkoutRef: string) {
    return this.stores.runTransaction(async (reader, writer) => {
      const order = await reader.orders.get(id);
      if (!order) throw new Error("Unknown order");
      if (order.checkoutRef === checkoutRef) return;
      if (!order.uid || order.checkoutRef || order.status !== "pending")
        throw new Error("Order cannot change checkout");
      writer.orders.attach(order, checkoutRef);
    });
  }

  /** Only for a verified, settled Stripe Checkout. Derive ownership from the order. */
  fulfill(input: Settlement) {
    const payment = settlementSchema.parse(input);
    return this.stores.runTransaction(async (reader, writer) => {
      const order = await reader.orders.byCheckout(payment.checkoutRef);
      if (!order || order.id !== payment.orderId || !sameOffer(order, payment))
        throw new Error("Checkout does not match order");
      const key = {
        provider: "stripe" as const,
        paymentRef: payment.paymentRef,
      };
      const id = purchaseId(key);
      const existing = await reader.purchases.get(key);
      if (order.status === "paid") {
        // Distinct Stripe events can report the same payment at different times.
        // Preserve the first timestamp, current owner and any refund.
        if (order.purchaseId !== id || existing?.orderId !== order.id)
          throw new Error("Conflicting settlement");
        return { purchaseId: id, created: false };
      }
      if (existing) throw new Error("Payment already recorded");
      writer.purchases.create(
        settledPurchase({
          ...key,
          orderId: order.id,
          uid: order.uid,
          bankId: order.bankId,
          productId: order.productId,
          currency: order.currency,
          amountMinor: order.amountMinor,
          paidAt: payment.paidAt,
        }),
      );
      writer.orders.markPaid(order, id);
      return { purchaseId: id, created: true };
    });
  }
}
