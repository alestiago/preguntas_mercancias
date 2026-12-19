import assert from "node:assert/strict";
import { test } from "node:test";
import Stripe from "stripe";
import type { CheckoutRequest } from "@repasar/user-repositories";
import { StripeClient, stripeClient } from "../src/index.ts";

const webhookSecret = "whsec_example";
const orderId = "6f1c2a4e-8b3d-4c5e-9f7a-1b2c3d4e5f60";
const paidSession = {
  id: "cs_paid",
  mode: "payment",
  payment_status: "paid",
  payment_intent: "pi_paid",
  currency: "eur",
  amount_total: 999,
  client_reference_id: orderId,
  metadata: { orderId, bankId: "mercancias", productId: "premium" },
};

function setup(live = false) {
  const stripe = new Stripe("sk_test_fixture");
  const payments = new StripeClient(stripe, { webhookSecret, live });
  function deliver(type: string, object: object, livemode = false) {
    const payload = JSON.stringify({
      id: "evt_example",
      type,
      livemode,
      created: 1_700_000_000,
      data: { object },
    });
    const signature = stripe.webhooks.generateTestHeaderString({
      payload,
      secret: webhookSecret,
    });
    return payments.verify(Buffer.from(payload), {
      "stripe-signature": signature,
    });
  }
  return { stripe, payments, deliver };
}

test("verify refuses deliveries that are unsigned, altered or from the other mode", () => {
  const { payments, deliver } = setup();
  assert.equal(payments.verify(Buffer.from("{}"), {}), null);
  assert.equal(
    payments.verify(Buffer.from("{}"), { "stripe-signature": "t=1,v1=0" }),
    null,
  );
  assert.equal(deliver("checkout.session.completed", paidSession, true), null);
  assert.equal(
    setup(true).deliver("checkout.session.completed", paidSession),
    null,
  );
});

test("a paid checkout settles its order in our terms", () => {
  const { deliver } = setup();
  const expected = {
    type: "paid",
    settlement: {
      checkoutRef: "cs_paid",
      orderId,
      paymentRef: "pi_paid",
      bankId: "mercancias",
      productId: "premium",
      currency: "EUR",
      amountMinor: 999,
      paidAt: 1_700_000_000_000,
    },
  };
  assert.deepEqual(deliver("checkout.session.completed", paidSession), expected);
  assert.deepEqual(
    deliver("checkout.session.async_payment_succeeded", paidSession),
    expected,
  );
  assert.deepEqual(
    deliver("checkout.session.completed", {
      ...paidSession,
      payment_status: "unpaid",
    }),
    { type: "ignored" },
  );
  assert.deepEqual(deliver("customer.created", {}), { type: "ignored" });
  // Missing details throw, so Stripe retries the delivery.
  assert.throws(() =>
    deliver("checkout.session.completed", {
      ...paidSession,
      client_reference_id: "other",
    }),
  );
});

test("only a full refund of a Checkout payment ends its grant", () => {
  const { deliver } = setup();
  const charge = {
    payment_intent: "pi_paid",
    metadata: paidSession.metadata,
    amount: 999,
    refunded: true,
    amount_refunded: 999,
  };
  assert.deepEqual(deliver("charge.refunded", charge), {
    type: "refunded",
    payment: { provider: "stripe", paymentRef: "pi_paid" },
    refundedAt: 1_700_000_000_000,
  });
  assert.deepEqual(
    deliver("charge.refunded", { ...charge, amount_refunded: 500 }),
    { type: "ignored" },
  );
  assert.deepEqual(deliver("charge.refunded", { ...charge, metadata: {} }), {
    type: "ignored",
  });
  assert.throws(() =>
    deliver("charge.refunded", { ...charge, payment_intent: null }),
  );
});

test("paid checkouts match the receipt address, payment and bank", async () => {
  const { stripe, payments } = setup();
  const session = (id: string, email: string, changes: object = {}) => ({
    id,
    payment_status: "paid",
    customer_details: { email },
    metadata: { bankId: "mercancias" },
    ...changes,
  });
  Object.assign(stripe.checkout.sessions, {
    list: async () => ({
      data: [
        session("cs_match", "Buyer@Example.com"),
        session("cs_other", "other@example.com"),
        session("cs_unpaid", "buyer@example.com", { payment_status: "unpaid" }),
        session("cs_bank", "buyer@example.com", {
          metadata: { bankId: "scs_celador" },
        }),
      ],
    }),
  });
  assert.deepEqual(
    await payments.findPaid("buyer@example.com", "mercancias"),
    [{ checkoutRef: "cs_match", receipt: "Buyer@Example.com" }],
  );
});

test("checkout reuses the order's session and is null once it is closed", async () => {
  const { stripe, payments } = setup();
  const request: CheckoutRequest = {
    orderId,
    checkoutRef: "cs_existing",
    bankId: "mercancias",
    productId: "premium",
    name: "Repasar Mercancías · Premium (365 días)",
    amountMinor: 999,
    currency: "EUR",
    successUrl: "https://mercancias.repasar.es/success",
    cancelUrl: "https://mercancias.repasar.es/cancel",
  };
  let status = "open";
  const created: { params: Stripe.Checkout.SessionCreateParams; key: string }[] =
    [];
  Object.assign(stripe.checkout.sessions, {
    retrieve: async (id: string) => ({ id, url: "https://pay/" + id, status }),
    create: async (
      params: Stripe.Checkout.SessionCreateParams,
      options: { idempotencyKey: string },
    ) => {
      created.push({ params, key: options.idempotencyKey });
      return { id: "cs_new", url: "https://pay/cs_new", status: "open" };
    },
  });
  assert.deepEqual(await payments.open(request), {
    ref: "cs_existing",
    url: "https://pay/cs_existing",
  });
  status = "expired";
  assert.equal(await payments.open(request), null);
  assert.deepEqual(await payments.open({ ...request, checkoutRef: null }), {
    ref: "cs_new",
    url: "https://pay/cs_new",
  });
  assert.equal(created.length, 1);
  const [{ params, key }] = created;
  assert.equal(key, orderId);
  assert.equal(params.client_reference_id, orderId);
  assert.equal(params.success_url, request.successUrl);
  assert.equal(params.cancel_url, request.cancelUrl);
  assert.deepEqual(params.line_items, [
    {
      quantity: 1,
      price_data: {
        currency: "eur",
        unit_amount: 999,
        product_data: { name: request.name },
      },
    },
  ]);
});

test("the factory refuses keys of the wrong kind", () => {
  assert.throws(() =>
    stripeClient({ secretKey: "pk_test_x", webhookSecret }),
  );
  assert.throws(() =>
    stripeClient({ secretKey: "sk_test_x", webhookSecret: "secret" }),
  );
  assert.equal(
    stripeClient({ secretKey: "sk_test_x", webhookSecret }).provider,
    "stripe",
  );
});
