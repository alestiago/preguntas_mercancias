import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import { emulatorClient, type Settlement } from "@repasar/firebase-client";
import { second } from "@repasar/ts-kit";
import { FakeClock } from "@repasar/ts-kit/testing";
import {
  BillingRepository,
  PurchasesRepository,
  RecoveryRepository,
  type PaymentEvent,
} from "../src/index.ts";
import {
  FakeAuth,
  FakeCheckout,
  FakeMail,
  fakeNotifications,
} from "./fakes.ts";
import { integration } from "./support.ts";

const receipt = "buyer@example.com";
const bankId = "mercancias";
const prices = {
  mercancias: {
    amountMinor: 999,
    successUrl: "https://mercancias.repasar.es/success",
    cancelUrl: "https://mercancias.repasar.es/cancel",
  },
};

function fixture() {
  const { stores } = emulatorClient();
  const clock = new FakeClock(Date.now());
  const auth = new FakeAuth();
  const webCheckout = new FakeCheckout();
  const mail = new FakeMail();
  const billing = new BillingRepository(
    stores,
    { webCheckout, notifications: [fakeNotifications] },
    prices,
    clock.now,
  );
  function deliver(event: PaymentEvent, headers = {}) {
    return billing.receive(
      "stripe",
      Buffer.from(JSON.stringify(event)),
      headers,
    );
  }
  return {
    stores,
    auth,
    webCheckout,
    mail,
    billing,
    deliver,
    purchases: new PurchasesRepository(stores, clock.now),
    recovery: new RecoveryRepository(
      stores,
      randomBytes(32),
      { auth, webCheckout, mail },
      clock.now,
    ),
    advance: (milliseconds: number) => clock.advance(milliseconds),
    /** Pays for one request of `uid` and lists its receipt under `receipt`. */
    async buy(uid: string, requestId = randomUUID()) {
      const result = await billing.checkout({
        uid,
        requestId,
        bankId,
        productId: "premium",
      });
      assert.equal(result.status, "open");
      const { orderId } = webCheckout.opened.at(-1)!;
      const settlement: Settlement = {
        checkoutRef: "cs_" + orderId,
        orderId,
        paymentRef: "pi_" + randomUUID(),
        bankId,
        productId: "premium",
        currency: "EUR",
        amountMinor: 999,
        paidAt: clock.time,
      };
      assert.equal(await deliver({ type: "paid", settlement }), "applied");
      webCheckout.paid.push({ checkoutRef: settlement.checkoutRef, receipt });
      return settlement;
    },
  };
}

integration("offers come from the configured prices of catalog banks", () => {
  const { stores, billing } = fixture();
  assert.equal(billing.available, true);
  assert.deepEqual(billing.offer(bankId, "premium"), {
    bankId,
    productId: "premium",
    amountMinor: 999,
    currency: "EUR",
    durationDays: 365,
  });
  // scs_celador is in the catalog without a price.
  for (const [bank, product] of [
    ["scs_celador", "premium"],
    ["other", "premium"],
    [bankId, "other"],
  ])
    assert.equal(billing.offer(bank, product), null);
  const unconfigured = new BillingRepository(stores, {}, prices);
  assert.equal(unconfigured.available, false);
  assert.equal(unconfigured.offer(bankId, "premium"), null);
});

integration(
  "checkout reuses one order and checkout per request and refuses paid or closed ones",
  async () => {
    const { billing, webCheckout, buy } = fixture();
    const uid = randomUUID();
    const input = { uid, requestId: randomUUID(), bankId, productId: "premium" };
    const first = await billing.checkout(input);
    assert.equal(first.status, "open");
    const [opened] = webCheckout.opened;
    assert.deepEqual(opened, {
      orderId: opened.orderId,
      checkoutRef: null,
      bankId,
      productId: "premium",
      name: "Repasar Mercancías · Premium (365 días)",
      amountMinor: 999,
      currency: "EUR",
      successUrl: prices.mercancias.successUrl,
      cancelUrl: prices.mercancias.cancelUrl,
    });
    assert.deepEqual(first, {
      status: "open",
      orderId: opened.orderId,
      url: "https://pay.example/cs_" + opened.orderId,
    });
    // A retry reopens the checkout attached to the same order.
    assert.deepEqual(await billing.checkout(input), first);
    assert.equal(webCheckout.opened[1].checkoutRef, "cs_" + opened.orderId);
    // The same request UUID from another account is another order.
    const other = await billing.checkout({ ...input, uid: randomUUID() });
    assert.notDeepEqual(other, first);
    assert.deepEqual(
      await billing.checkout({ ...input, bankId: "scs_celador" }),
      { status: "not-on-sale" },
    );
    const paid = randomUUID();
    await buy(uid, paid);
    assert.deepEqual(await billing.checkout({ ...input, requestId: paid }), {
      status: "paid",
    });
    webCheckout.closed = true;
    assert.deepEqual(
      await billing.checkout({ ...input, requestId: randomUUID() }),
      { status: "closed" },
    );
  },
);

integration(
  "notifications are verified per provider, then settle payments and refunds",
  async () => {
    const { billing, deliver, purchases, buy } = fixture();
    const body = Buffer.from(JSON.stringify({ type: "ignored" }));
    assert.equal(await billing.receive("other", body, {}), "unknown-provider");
    assert.equal(await billing.receive("app_store", body, {}), "unconfigured");
    assert.equal(
      await deliver({ type: "ignored" }, { "x-forged": "1" }),
      "rejected",
    );
    assert.equal(await deliver({ type: "ignored" }), "applied");
    const uid = randomUUID();
    const payment = { provider: "stripe" as const, paymentRef: "pi_" + randomUUID() };
    // A refund that arrives before its payment throws, so the provider retries.
    await assert.rejects(
      deliver({ type: "refunded", payment, refundedAt: Date.now() }),
    );
    const settlement = await buy(uid);
    assert.equal((await purchases.activePremiums(uid)).length, 1);
    assert.equal(
      await deliver({
        type: "refunded",
        payment: { provider: "stripe", paymentRef: settlement.paymentRef },
        refundedAt: Date.now(),
      }),
      "applied",
    );
    assert.deepEqual(await purchases.activePremiums(uid), []);
  },
);

integration(
  "recovery mails the receipt address and moves the purchase between guests",
  async () => {
    const { auth, mail, recovery, purchases, buy } = fixture();
    const buyer = auth.add(randomUUID());
    const recipient = auth.add(randomUUID());
    const other = auth.add(randomUUID());
    await buy(buyer);
    const start = { targetUid: recipient, email: receipt, bankId };
    const requestId = await recovery.start(start);
    assert.equal(mail.sent.length, 1);
    assert.equal(mail.sent[0].to, receipt);
    const code = mail.code!;
    assert.equal(
      await recovery.confirm({ requestId, targetUid: other, code }),
      "invalid",
    );
    assert.equal(
      await recovery.confirm({ requestId: randomUUID(), targetUid: recipient, code }),
      "invalid",
    );
    assert.equal(
      await recovery.confirm({ requestId, targetUid: recipient, code }),
      "recovered",
    );
    assert.deepEqual(await purchases.activePremiums(buyer), []);
    assert.equal((await purchases.activePremiums(recipient)).length, 1);
  },
);

integration(
  "recovery conceals misses and stops when either account is not a guest",
  async () => {
    const { auth, mail, recovery, buy, advance } = fixture();
    const buyer = auth.add(randomUUID());
    const recipient = auth.add(randomUUID());
    await buy(buyer);
    const start = { targetUid: recipient, email: receipt, bankId };
    // The fake lists every receipt, so the repository's own bank check refuses this one.
    await recovery.start({ ...start, bankId: "scs_enfermero" });
    const linked = auth.add(randomUUID(), { email: "linked@example.com" });
    await recovery.start({ ...start, targetUid: linked });
    assert.equal(mail.sent.length, 0);

    const requestId = await recovery.start(start);
    const code = mail.code!;
    auth.add(buyer, { email: "buyer@example.com" });
    assert.equal(
      await recovery.confirm({ requestId, targetUid: recipient, code }),
      "invalid",
    );
    advance(61 * second);
    await recovery.start(start);
    assert.equal(mail.sent.length, 1);
  },
);

integration(
  "recovery answers the same when mail fails and refuses without its clients",
  async () => {
    const { stores, auth, mail, recovery, buy } = fixture();
    const buyer = auth.add(randomUUID());
    const recipient = auth.add(randomUUID());
    await buy(buyer);
    mail.send = async () => {
      throw new Error("SMTP down");
    };
    const requestId = await recovery.start({
      targetUid: recipient,
      email: receipt,
      bankId,
    });
    assert.match(requestId, /^[0-9a-f-]{36}$/);
    const unconfigured = new RecoveryRepository(stores, randomBytes(32), {
      auth,
    });
    assert.equal(unconfigured.available, false);
    await assert.rejects(
      unconfigured.start({ targetUid: recipient, email: receipt, bankId }),
      /not configured/,
    );
  },
);
