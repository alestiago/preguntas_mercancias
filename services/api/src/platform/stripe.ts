import Stripe from "stripe";
import { z } from "zod";
import type { OrderDocument } from "@repasar/firebase-client";
import type { Runtime } from "./runtime.js";
import type { FastifyInstance } from "fastify";
import { bankIds, catalog, isBank, type BankId } from "./catalog.js";

/** What one bank's Premium costs and where Checkout returns to. */
export interface Offer {
  amountMinor: number;
  successUrl: string;
  cancelUrl: string;
}

export interface Billing {
  stripe: Stripe;
  endpointSecret: string;
  live: boolean;
  /** Only the banks on sale. */
  offers: Partial<Record<BankId, Offer>>;
}

const https = z.url({ protocol: /^https$/ });
const offersSchema = z
  // Each key must be a catalog bank. Banks left out are not on sale.
  .partialRecord(
    z.enum(bankIds),
    z.strictObject({
      eurCents: z.int().positive().max(99999999),
      successUrl: https,
      cancelUrl: https,
    }),
  )
  .refine((offers) => Object.keys(offers).length > 0, "Expected an offer");

/** `PREMIUM_OFFERS` is JSON: `{"<bank>": {"eurCents", "successUrl", "cancelUrl"}}`. */
export function parseOffers(json: string | undefined) {
  const parsed = offersSchema.parse(JSON.parse(json ?? ""));
  return Object.fromEntries(
    Object.entries(parsed).map(([bankId, offer]) => [
      bankId,
      {
        amountMinor: offer.eurCents,
        successUrl: offer.successUrl,
        cancelUrl: offer.cancelUrl,
      },
    ]),
  ) as Billing["offers"];
}

export function createBilling(env: NodeJS.ProcessEnv): Billing {
  const key = z
    .string()
    .regex(/^sk_(live|test)_/)
    .parse(env.STRIPE_SECRET_KEY);
  return {
    stripe: new Stripe(key),
    live: key.startsWith("sk_live_"),
    endpointSecret: z
      .string()
      .startsWith("whsec_")
      .parse(env.STRIPE_WEBHOOK_SECRET),
    offers: parseOffers(env.PREMIUM_OFFERS),
  };
}

export async function checkout(billing: Billing, order: OrderDocument) {
  const offer = isBank(order.bankId) ? billing.offers[order.bankId] : undefined;
  if (!offer) throw new Error("The order's bank is not on sale");
  const product = catalog[order.bankId as BankId];
  const metadata = {
    orderId: order.id,
    bankId: order.bankId,
    productId: order.productId,
  };
  const sessions = billing.stripe.checkout.sessions;
  const session = order.checkoutRef
    ? await sessions.retrieve(order.checkoutRef)
    : await sessions.create(
        {
          mode: "payment",
          client_reference_id: order.id,
          metadata,
          payment_intent_data: { metadata },
          line_items: [
            {
              quantity: 1,
              price_data: {
                currency: order.currency.toLowerCase(),
                unit_amount: order.amountMinor,
                product_data: {
                  name: `${product.name} · Premium (365 días)`,
                },
              },
            },
          ],
          success_url: offer.successUrl,
          cancel_url: offer.cancelUrl,
        },
        { idempotencyKey: order.id },
      );
  return session;
}

export async function processEvent(runtime: Runtime, event: Stripe.Event) {
  if (
    event.type === "checkout.session.completed" ||
    event.type === "checkout.session.async_payment_succeeded"
  ) {
    const session = event.data.object;
    if (session.mode !== "payment" || session.payment_status !== "paid") return;
    const metadata = session.metadata;
    const intent = session.payment_intent;
    const paymentRef = typeof intent === "string" ? intent : intent?.id;
    if (
      !metadata?.orderId ||
      metadata.orderId !== session.client_reference_id ||
      metadata.productId !== "premium" ||
      !metadata.bankId ||
      !paymentRef ||
      !session.currency ||
      session.amount_total === null
    )
      throw new Error("Missing checkout details");
    await runtime.orders.fulfill({
      checkoutRef: session.id,
      orderId: metadata.orderId,
      paymentRef,
      bankId: metadata.bankId,
      productId: "premium",
      currency: session.currency.toUpperCase(),
      amountMinor: session.amount_total,
      paidAt: event.created * 1000,
    });
  } else if (event.type === "charge.refunded") {
    const charge = event.data.object;
    if (
      !charge.refunded ||
      charge.amount_refunded !== charge.amount ||
      !charge.metadata?.orderId
    )
      return;
    const intent = charge.payment_intent;
    const paymentRef = typeof intent === "string" ? intent : intent?.id;
    if (!paymentRef) throw new Error("Missing payment reference");
    await runtime.purchases.recordFullRefund(
      { provider: "stripe", paymentRef },
      event.created * 1000,
    );
  }
}

export function registerStripe(server: FastifyInstance, runtime: Runtime) {
  server.register(async (webhook) => {
    // Signature verification requires the original bytes, including whitespace.
    webhook.removeContentTypeParser("application/json");
    webhook.addContentTypeParser(
      "application/json",
      { parseAs: "buffer" },
      (_, body, done) => done(null, body),
    );
    webhook.post<{ Body: Buffer }>(
      "/webhooks/stripe",
      async (request, reply) => {
        const billing = runtime.billing;
        if (!billing) return reply.code(503).send();
        let event: Stripe.Event;
        try {
          const signature = request.headers["stripe-signature"];
          if (typeof signature !== "string") return reply.code(400).send();
          event = billing.stripe.webhooks.constructEvent(
            request.body,
            signature,
            billing.endpointSecret,
          );
          if (event.livemode !== billing.live) return reply.code(400).send();
        } catch {
          return reply.code(400).send();
        }
        try {
          await processEvent(runtime, event);
          return reply.code(204).send();
        } catch {
          // Non-success asks Stripe to retry, including refunds received before payment.
          return reply.code(500).send();
        }
      },
    );
  });
}
