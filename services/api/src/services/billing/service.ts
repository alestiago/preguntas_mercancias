import { Code, ConnectError, type ServiceImpl } from "@connectrpc/connect";
import { createHash } from "node:crypto";
import { z } from "zod";
import type { BillingService } from "../../../gen/repasar/api/services/billing/v1/service_pb.js";
import type { Runtime } from "../../platform/runtime.js";
import { current } from "../../platform/auth.js";
import { isBank } from "../../platform/catalog.js";
import { invalid, unavailable } from "../../platform/errors.js";
import { checkout } from "../../platform/stripe.js";

// Scope the caller's retry UUID to the authenticated owner.
function orderId(uid: string, requestId: string) {
  const digest = createHash("sha256")
    .update(JSON.stringify([uid, requestId]))
    .digest("hex");
  return [
    digest.slice(0, 8),
    digest.slice(8, 12),
    "8" + digest.slice(13, 16),
    "8" + digest.slice(17, 20),
    digest.slice(20, 32),
  ].join("-");
}

export function createBillingService(
  runtime: Runtime,
): ServiceImpl<typeof BillingService> {
  function offer({ bankId, productId }: { bankId: string; productId: string }) {
    if (!isBank(bankId) || productId !== "premium")
      throw new ConnectError("Unknown offer", Code.NotFound);
    if (!runtime.billing) unavailable();
    // A catalog bank without a configured price is not on sale yet.
    const offer = runtime.billing.offers[bankId];
    if (!offer) throw new ConnectError("Unknown offer", Code.NotFound);
    return {
      bankId,
      productId: "premium" as const,
      amountMinor: offer.amountMinor,
      currency: "EUR",
    };
  }
  return {
    getOffer(request) {
      return { ...offer(request), durationDays: 365 };
    },
    async createCheckout(request, context) {
      const product = offer(request);
      if (!runtime.billing) unavailable();
      const { uid } = current(context);
      if (!z.uuidv4().safeParse(request.requestId).success)
        invalid("Expected request UUID");
      const id = orderId(uid, request.requestId);
      const order = await runtime.orders.create({ id, uid, ...product });
      if (order.status === "paid")
        throw new ConnectError("Already paid", Code.AlreadyExists);
      const session = await checkout(runtime.billing, order);
      if (!session.url || session.status !== "open")
        throw new ConnectError("Checkout unavailable", Code.FailedPrecondition);
      await runtime.orders.attachCheckout(id, session.id);
      return { orderId: id, checkoutUrl: session.url };
    },
  };
}
