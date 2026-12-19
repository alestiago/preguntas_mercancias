import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import { test, type TestContext } from "node:test";
import { emulatorClient, firebaseClient } from "@repasar/firebase-client";
import { create, fromBinary, toBinary } from "@bufbuild/protobuf";
import {
  GetOfferRequestSchema,
  GetOfferResponseSchema,
} from "../gen/repasar/api/services/billing/v1/get_offer_pb.js";
import Stripe from "stripe";
import { createServer } from "../src/app.js";
import { StripeClient } from "@repasar/stripe-client";
import { parseWebPrices } from "../src/platform/payments/web-prices.js";

const bank = { bankId: "mercancias" };
const integration = process.env.FIRESTORE_EMULATOR_HOST ? test : test.skip;
const origin = "https://mercancias.repasar.es";
const product = { bankId: "mercancias", productId: "premium" };
const nursing = { bankId: "scs_enfermero", productId: "premium" };
const routes: Record<string, string[]> = {
  Sessions: ["Open", "Replace", "Current", "Revoke", "List", "RecordActivity"],
  Entitlements: ["GetEntitlements"],
  Accounts: ["DeleteAccount", "TransferPurchase"],
  Recovery: ["StartRecovery", "ConfirmRecovery"],
  Billing: ["GetOffer", "CreateCheckout"],
};
const device = () => ({
  key: randomUUID(),
  kind: "DEVICE_KIND_PHONE",
  platform: "iOS",
  name: "Phone",
});
const receipt = "receipt@example.com";
const endpointSecret = "whsec_example";
const headers = { "connect-protocol-version": "1", origin };
const nursingOrigin = "https://enfermeria.repasar.es";
type CheckoutParams = {
  metadata: { orderId: string; bankId: string; productId: string };
  client_reference_id: string;
  success_url: string;
  line_items: {
    price_data: { unit_amount: number; product_data: { name: string } };
  }[];
};

async function setup(t: TestContext, emulate = false) {
  const firebase = emulate ? emulatorClient() : firebaseClient("demo-repasar");
  // The real adapter over a stubbed SDK: Checkout calls stay local.
  const stripe = new Stripe("sk_test_fixture");
  const payments = new StripeClient(stripe, {
    webhookSecret: endpointSecret,
    live: false,
  });
  // scs_celador is in the catalog but not on sale.
  const prices = parseWebPrices(
    JSON.stringify({
      mercancias: {
        eurCents: 999,
        successUrl: origin + "/success",
        cancelUrl: origin + "/cancel",
      },
      scs_enfermero: {
        eurCents: 1499,
        successUrl: nursingOrigin + "/success",
        cancelUrl: nursingOrigin + "/cancel",
      },
    }),
  );
  const calls: string[] = [];
  const checkouts: CheckoutParams[] = [];
  const mail: string[] = [];
  const checkoutRef = "cs_" + randomUUID();
  const intent = "pi_" + randomUUID();
  const session = {
    id: checkoutRef,
    url: "https://checkout.stripe.com/example",
    status: "open",
    mode: "payment",
    amount_total: 999,
    currency: "eur",
    payment_status: "paid",
    payment_intent: intent,
    customer_details: { email: receipt },
    client_reference_id: "",
    metadata: { ...product, orderId: "" },
  };
  Object.assign(stripe.checkout.sessions, {
    create: async (
      params: CheckoutParams,
      options: { idempotencyKey: string },
    ) => {
      calls.push(options.idempotencyKey);
      checkouts.push(params);
      session.metadata = params.metadata;
      session.client_reference_id = params.client_reference_id;
      return session;
    },
    retrieve: async () => session,
    list: async () => ({ data: [session] }),
  });
  let now = Date.now();
  const server = await createServer({
    origins: [origin],
    secret: randomBytes(32),
    clock: () => now,
    firebase,
    webCheckout: payments,
    prices,
    paymentNotifications: [payments],
    mail: {
      send: async ({ to, text }) => {
        assert.equal(to, receipt);
        mail.push(text.match(/\d{8}/)![0]);
      },
    },
  });
  t.after(() => server.close());
  function rpc(
    method: string,
    payload: object = {},
    extra: Record<string, string> = {},
  ) {
    const service = Object.keys(routes).find((key) =>
      routes[key].includes(method),
    )!;
    return server.inject({
      method: "POST",
      url:
        "/repasar.api.services." +
        service.toLowerCase() +
        ".v1." +
        service +
        "Service/" +
        method,
      headers: { ...headers, ...extra },
      payload,
    });
  }
  async function success(
    method: string,
    payload: object = {},
    extra: Record<string, string> = {},
  ) {
    const result = await rpc(method, payload, extra);
    assert.equal(result.statusCode, 200, method + " " + result.body);
    return result;
  }
  async function guest() {
    assert.equal(process.env.FIREBASE_AUTH_EMULATOR_HOST, "127.0.0.1:9099");
    const result = await fetch(
      "http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo",
      {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: '{"returnSecureToken":true}',
      },
    );
    assert.equal(result.status, 200);
    const { idToken, localId } = (await result.json()) as {
      idToken: string;
      localId: string;
    };
    const auth = { authorization: "Bearer " + idToken };
    const signIn = async (input = device(), bankId = product.bankId) =>
      success("Open", { device: input, bankId }, auth);
    const firstDevice = device();
    const response = await signIn(firstDevice);
    const cookie = cookieOf(response.headers);
    return { uid: localId, auth, signIn, cookie, firstDevice };
  }
  function webhook(type: string, object: object, valid = true) {
    const payload = JSON.stringify(
      {
        id: "evt_" + randomUUID(),
        type,
        livemode: false,
        created: Math.floor(now / 1000),
        data: { object },
      },
      null,
      2,
    );
    const signature = stripe.webhooks.generateTestHeaderString({
      payload,
      secret: endpointSecret,
    });
    return server.inject({
      method: "POST",
      url: "/webhooks/stripe",
      payload: valid ? payload : payload + " ",
      headers: {
        "content-type": "application/json",
        "stripe-signature": signature,
      },
    });
  }
  return {
    server,
    rpc,
    success,
    guest,
    session,
    webhook,
    mail,
    calls,
    checkouts,
    firebase,
    advance: (ms: number) => {
      now += ms;
    },
  };
}

function cookieOf(response: { "set-cookie"?: string | string[] }) {
  const value = String(response["set-cookie"]);
  assert.match(
    value,
    /^__Host-repasar=.*; Path=\/; Secure; HttpOnly; SameSite=Lax/,
  );
  return { cookie: value.split(";")[0] };
}

test("all RPCs except the offer deny unauthenticated calls before accessing data", async (t) => {
  const { rpc, server, success, webhook } = await setup(t);
  assert.equal((await server.inject({ url: "/health" })).statusCode, 200);
  for (const name of Object.values(routes).flat()) {
    if (name === "GetOffer") continue;
    const result = await rpc(name);
    assert.equal(result.statusCode, 401, name + " " + result.body);
  }
  const offer = await success("GetOffer", product);
  assert.deepEqual(offer.json(), {
    ...product,
    currency: "EUR",
    amountMinor: 999,
    durationDays: 365,
  });
  assert.equal(offer.headers["access-control-allow-origin"], origin);
  assert.equal(
    (await rpc("GetOffer", { ...product, bankId: "other" })).statusCode,
    404,
  );
  assert.equal((await success("GetOffer", nursing)).json().amountMinor, 1499);
  assert.equal(
    (await rpc("GetOffer", { ...product, bankId: "scs_celador" })).statusCode,
    404,
  );
  assert.equal(
    (await rpc("Open", {}, { origin: "https://other.invalid" })).statusCode,
    403,
  );
  assert.equal(
    (await rpc("Open", {}, { "connect-protocol-version": "" })).statusCode,
    403,
  );
  assert.equal(
    (await webhook("checkout.session.completed", {}, false)).statusCode,
    400,
  );
  const deliver = (provider: string) =>
    server.inject({ method: "POST", url: "/webhooks/" + provider });
  // A known provider without settings asks for a retry; an unknown one does not exist.
  assert.equal((await deliver("app_store")).statusCode, 503);
  assert.equal((await deliver("other")).statusCode, 404);
  assert.equal(
    (
      await webhook("checkout.session.completed", {
        mode: "payment",
        payment_status: "unpaid",
      })
    ).statusCode,
    204,
  );
});

integration(
  "open, reuse, replace, revoke, activity and expiry enforce session generations",
  async (t) => {
    const { guest, rpc, success, advance } = await setup(t, true);
    const a = await guest();
    const b = device(),
      c = device();
    const second = await a.signIn(b);
    const again = await a.signIn(b);
    assert.equal(second.json().session.handle, again.json().session.handle);
    const active = cookieOf(again.headers);
    assert.equal(
      (await rpc("Current", {}, cookieOf(second.headers))).statusCode,
      401,
    );
    assert.equal(
      (await success("Current", {}, active)).json().session.uid,
      a.uid,
    );
    const { limit } = (await a.signIn(c)).json();
    assert.equal(limit.choices.length, 2);
    const { challenge } = limit.choices[0];
    assert.notEqual(
      (
        await rpc(
          "Replace",
          { device: b, challenge, bankId: product.bankId },
          a.auth,
        )
      ).statusCode,
      200,
    );
    const replaced = await success(
      "Replace",
      { device: c, challenge, bankId: product.bankId },
      a.auth,
    );
    assert.equal((await rpc("Current", {}, a.cookie)).statusCode, 401);
    assert.notEqual(
      (
        await rpc(
          "Replace",
          { device: c, challenge, bankId: product.bankId },
          a.auth,
        )
      ).statusCode,
      200,
    );
    const third = cookieOf(replaced.headers);
    assert.equal(
      (await rpc("Open", { device: a.firstDevice, ...bank }, a.auth))
        .statusCode,
      401,
    );
    const list = (await success("List", {}, third)).json();
    assert.equal(list.devices.length, 3);
    assert.equal(
      list.devices.filter((item: { current: boolean }) => item.current).length,
      1,
    );
    assert.ok(!JSON.stringify(list).includes(c.key));
    advance(301000);
    assert.equal(
      (await success("RecordActivity", {}, third)).json().updated,
      true,
    );
    assert.deepEqual((await success("RecordActivity", {}, third)).json(), {});
    assert.equal(
      (await rpc("Open", { device: c, ...bank }, a.auth)).statusCode,
      401,
    );
    await success("Revoke", { handle: again.json().session.handle }, third);
    assert.equal((await rpc("Current", {}, active)).statusCode, 401);
    advance(31 * 86400000);
    assert.equal((await rpc("Current", {}, third)).statusCode, 401);
  },
);

integration(
  "verified Stripe fulfillment, recovery, account transfer and full refund",
  async (t) => {
    const { guest, success, rpc, session, calls, webhook, mail, advance } =
      await setup(t, true);
    const buyer = await guest(),
      recipient = await guest(),
      other = await guest();
    const checkout = { ...product, requestId: randomUUID() };
    const order = (
      await success("CreateCheckout", checkout, buyer.cookie)
    ).json();
    assert.equal(order.checkoutUrl, session.url);
    await success("CreateCheckout", checkout, buyer.cookie);
    assert.deepEqual(calls, [order.orderId]);
    const grants = async (cookie: { cookie: string }) =>
      (
        await success("GetEntitlements", { bankId: product.bankId }, cookie)
      ).json().grants ?? [];
    assert.deepEqual(await grants(buyer.cookie), []);
    assert.equal(
      (await webhook("checkout.session.completed", session, false)).statusCode,
      400,
    );
    assert.equal(
      (
        await webhook("checkout.session.completed", {
          ...session,
          amount_total: 1,
        })
      ).statusCode,
      500,
    );
    assert.deepEqual(await grants(buyer.cookie), []);
    assert.equal(
      (await webhook("checkout.session.async_payment_succeeded", session))
        .statusCode,
      204,
    );
    assert.equal(
      (await webhook("checkout.session.completed", session)).statusCode,
      204,
    );
    const [grant] = await grants(buyer.cookie);
    assert.equal(grant.bankId, product.bankId);
    assert.deepEqual(
      (await success("GetEntitlements", {}, buyer.cookie)).json(),
      { grants: [grant] },
    );
    advance(2000);
    assert.equal(
      (await webhook("checkout.session.completed", session)).statusCode,
      204,
    );
    assert.deepEqual(await grants(buyer.cookie), [grant]);
    assert.equal(
      Number(grant.expiresAtMs) - Number(grant.paidAtMs),
      365 * 86400000,
    );
    assert.deepEqual(await grants(recipient.cookie), []);
    const recovery = { bankId: product.bankId, email: receipt };
    const { requestId } = (
      await success("StartRecovery", recovery, recipient.cookie)
    ).json();
    assert.equal(mail.length, 1);
    const confirmation = { requestId, code: mail[0], confirm: true };
    assert.equal(
      (await rpc("ConfirmRecovery", confirmation, other.cookie)).statusCode,
      403,
    );
    await success("ConfirmRecovery", confirmation, recipient.cookie);
    assert.equal(
      (await rpc("ConfirmRecovery", confirmation, recipient.cookie)).statusCode,
      403,
    );
    assert.deepEqual(await grants(buyer.cookie), []);
    assert.deepEqual(await grants(recipient.cookie), [grant]);
    const transfer = { purchaseId: grant.purchaseId, consent: true };
    assert.equal(
      (
        await rpc("TransferPurchase", transfer, {
          ...other.cookie,
          ...other.auth,
        })
      ).statusCode,
      401,
    );
    await success("TransferPurchase", transfer, {
      ...other.cookie,
      ...other.auth,
      "x-repasar-source-token": recipient.auth.authorization,
    });
    assert.deepEqual(await grants(other.cookie), [grant]);
    const charge = {
      payment_intent: session.payment_intent,
      metadata: session.metadata,
      amount: 999,
      refunded: true,
      amount_refunded: 999,
    };
    assert.equal((await webhook("charge.refunded", charge)).statusCode, 204);
    assert.deepEqual(await grants(other.cookie), []);
    assert.equal(
      (await webhook("checkout.session.completed", session)).statusCode,
      204,
    );
    assert.deepEqual(await grants(other.cookie), []);
  },
);

integration(
  "deletion requires fresh proof for the current UID and clears its sessions",
  async (t) => {
    const { guest, success, rpc, firebase } = await setup(t, true);
    const buyer = await guest(),
      other = await guest();
    const payload = { confirm: true };
    assert.equal(
      (await rpc("DeleteAccount", payload, { ...buyer.cookie, ...other.auth }))
        .statusCode,
      401,
    );
    const result = await success("DeleteAccount", payload, {
      ...buyer.cookie,
      ...buyer.auth,
    });
    assert.match(String(result.headers["set-cookie"]), /Max-Age=0/);
    assert.equal((await rpc("Current", {}, buyer.cookie)).statusCode, 401);
    await assert.rejects(firebase.auth.getUser(buyer.uid), {
      code: "auth/user-not-found",
    });
    assert.deepEqual(
      await firebase.stores.reader.accountSessions.devices(buyer.uid),
      [],
    );
  },
);

integration(
  "each product has its own device limit, devices and checkout",
  async (t) => {
    const { guest, rpc, success, checkouts } = await setup(t, true);
    const a = await guest();
    await a.signIn();
    assert.ok((await a.signIn()).json().limit);
    const opened = await a.signIn(a.firstDevice, nursing.bankId);
    const session = opened.json().session;
    assert.equal(session.bankId, nursing.bankId);
    const cookie = cookieOf(opened.headers);
    assert.match(cookie.cookie, /\.scs_enfermero\./);
    assert.equal(
      (await success("Current", {}, cookie)).json().session.bankId,
      nursing.bankId,
    );
    assert.equal(
      (await success("Current", {}, a.cookie)).json().session.bankId,
      product.bankId,
    );
    const list = (await success("List", {}, cookie)).json();
    assert.equal(list.devices.length, 1);
    assert.equal(list.limit, 2);
    assert.equal(
      (await success("List", {}, a.cookie)).json().devices.length,
      2,
    );
    const mercancias = (await success("List", {}, a.cookie)).json().devices;
    assert.equal(
      (await rpc("Revoke", { handle: mercancias[0].handle }, cookie))
        .statusCode,
      404,
    );
    for (const bankId of ["", "other"])
      assert.equal(
        (await rpc("Open", { device: device(), bankId }, a.auth)).statusCode,
        400,
      );
    const forged = a.cookie.cookie.replace(".mercancias.", ".scs_celador.");
    assert.equal(
      (await rpc("Current", {}, { cookie: forged })).statusCode,
      401,
    );

    await success(
      "CreateCheckout",
      { ...nursing, requestId: randomUUID() },
      cookie,
    );
    const [params] = checkouts.slice(-1);
    assert.equal(params.metadata.bankId, nursing.bankId);
    assert.equal(params.success_url, nursingOrigin + "/success");
    assert.equal(params.line_items[0].price_data.unit_amount, 1499);
    assert.equal(
      params.line_items[0].price_data.product_data.name,
      "Repasar Enfermería SCS · Premium (365 días)",
    );
    assert.equal(
      (
        await rpc(
          "CreateCheckout",
          { ...nursing, bankId: "scs_celador", requestId: randomUUID() },
          cookie,
        )
      ).statusCode,
      404,
    );
  },
);

test("binary Connect requests and allowed credentialed preflight", async (t) => {
  const { server } = await setup(t);
  const url = "/repasar.api.services.billing.v1.BillingService/GetOffer";
  const preflight = await server.inject({
    method: "OPTIONS",
    url,
    headers: {
      origin,
      "access-control-request-method": "POST",
      "access-control-request-headers": "content-type,connect-protocol-version",
    },
  });
  assert.equal(preflight.statusCode, 204);
  assert.equal(preflight.headers["access-control-allow-credentials"], "true");
  const response = await server.inject({
    method: "POST",
    url,
    headers: { ...headers, "content-type": "application/proto" },
    payload: Buffer.from(
      toBinary(GetOfferRequestSchema, create(GetOfferRequestSchema, product)),
    ),
  });
  assert.equal(response.statusCode, 200);
  assert.equal(
    fromBinary(GetOfferResponseSchema, response.rawPayload).durationDays,
    365,
  );
});

integration(
  "expired choices, disabled users and cross-account revocations are refused",
  async (t) => {
    const { guest, rpc, advance, firebase } = await setup(t, true);
    const a = await guest(),
      b = await guest();
    const second = await a.signIn();
    const third = device();
    const result = await a.signIn(third);
    const { challenge } = result.json().limit.choices[0];
    advance(121000);
    assert.notEqual(
      (
        await rpc(
          "Replace",
          { device: third, challenge, bankId: product.bankId },
          a.auth,
        )
      ).statusCode,
      200,
    );
    assert.equal(
      (await rpc("Revoke", { handle: second.json().session.handle }, b.cookie))
        .statusCode,
      404,
    );
    await firebase.auth.updateUser(a.uid, { disabled: true });
    assert.equal((await rpc("Current", {}, a.cookie)).statusCode, 401);
  },
);

test("recovery attempts have a bounded per-instance request budget", async (t) => {
  const { rpc } = await setup(t);
  for (let i = 0; i < 10; i++)
    assert.equal((await rpc("StartRecovery")).statusCode, 401);
  assert.equal((await rpc("StartRecovery")).statusCode, 429);
});

integration(
  "receipt recovery conceals misses and stops when the owner links an account",
  async (t) => {
    const { guest, success, rpc, session, webhook, mail, firebase, advance } =
      await setup(t, true);
    const buyer = await guest();
    const recipient = await guest();
    await success(
      "CreateCheckout",
      { ...product, requestId: randomUUID() },
      buyer.cookie,
    );
    assert.equal(
      (await webhook("checkout.session.completed", session)).statusCode,
      204,
    );
    async function requestCode(email: string) {
      const result = await success(
        "StartRecovery",
        { bankId: product.bankId, email },
        recipient.cookie,
      );
      assert.deepEqual(Object.keys(result.json()), ["requestId"]);
      return result.json().requestId;
    }
    await requestCode("wrong@example.com");
    assert.equal(mail.length, 0);
    const requestId = await requestCode(receipt);
    assert.equal(mail.length, 1);
    await firebase.auth.updateUser(buyer.uid, {
      email: randomUUID() + "@example.com",
    });
    const result = await rpc(
      "ConfirmRecovery",
      { requestId, code: mail[0], confirm: true },
      recipient.cookie,
    );
    assert.equal(result.statusCode, 403);
    advance(61000);
    await requestCode(receipt);
    assert.equal(mail.length, 1);
    const access = await success(
      "GetEntitlements",
      { bankId: product.bankId },
      recipient.cookie,
    );
    assert.deepEqual(access.json().grants ?? [], []);
  },
);
