import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import {
  emulatorClient,
  orderId,
  type Settlement,
} from "@repasar/firebase-client";
import { day, minute } from "@repasar/ts-kit";
import { FakeClock } from "@repasar/ts-kit/testing";
import {
  OrdersRepository,
  PurchasesRepository,
  RecoveryCodesRepository,
  AccountLifecycleRepository,
  AccountSessionsRepository,
} from "../src/index.ts";
import { FakeAuth } from "./fakes.ts";
import { integration } from "./support.ts";

const offer = {
  bankId: "mercancias",
  productId: "premium",
  amountMinor: 1999,
  currency: "EUR",
} as const;
const start = Date.UTC(2026, 0, 1);

function fixture() {
  const { stores } = emulatorClient();
  const clock = new FakeClock(start);
  const orders = new OrdersRepository(stores, clock.now);
  const auth = new FakeAuth();
  return {
    reader: stores.reader,
    orders,
    auth,
    purchases: new PurchasesRepository(stores, clock.now),
    recovery: new RecoveryCodesRepository(stores, randomBytes(32), clock.now),
    accounts: new AccountLifecycleRepository(stores, auth, clock.now),
    sessions: new AccountSessionsRepository(stores, clock.now),
    advance: (milliseconds: number) => clock.advance(milliseconds),
    async checkout(uid: string) {
      const order = await orders.create({
        ...offer,
        id: orderId({ uid, requestId: randomUUID() }),
        uid,
      });
      const payment: Settlement = {
        ...offer,
        orderId: order.id,
        checkoutRef: "cs_" + randomUUID(),
        paymentRef: "pi_" + randomUUID(),
        paidAt: clock.time,
      };
      await orders.attachCheckout(order.id, payment.checkoutRef);
      return payment;
    },
  };
}

integration(
  "order retries, unique Checkout binding and atomic single-payment fulfillment",
  async () => {
    const { orders, reader, purchases, checkout } = fixture();
    const uid = randomUUID();
    const payment = await checkout(uid);
    const original = await orders.create({
      ...offer,
      id: payment.orderId,
      uid,
    });
    assert.equal(original.checkoutRef, payment.checkoutRef);
    await assert.rejects(
      orders.create({ ...offer, id: payment.orderId, uid: randomUUID() }),
      /conflict/,
    );
    await orders.attachCheckout(original.id, payment.checkoutRef);
    await assert.rejects(orders.attachCheckout(original.id, "different"));
    const other = await orders.create({
      ...offer,
      id: orderId({ uid, requestId: randomUUID() }),
      uid,
    });
    await assert.rejects(orders.attachCheckout(other.id, payment.checkoutRef));
    assert.equal((await reader.orders.get(other.id))?.checkoutRef, null);
    for (const change of [
      { orderId: other.id },
      { amountMinor: 100 },
      { currency: "USD" },
      { bankId: "other" },
    ]) {
      await assert.rejects(
        orders.fulfill({ ...payment, ...change }),
        /does not match/,
      );
    }
    assert.deepEqual(await purchases.list(uid), []);
    assert.equal((await reader.orders.get(original.id))?.status, "pending");
    const outcomes = await Promise.all([
      orders.fulfill(payment),
      orders.fulfill(payment),
    ]);
    assert.equal(outcomes.filter((item) => item.created).length, 1);
    const id = outcomes[0].purchaseId;
    assert.equal(
      (await reader.orders.byCheckout(payment.checkoutRef))?.purchaseId,
      id,
    );
    assert.equal((await purchases.activePremium(uid, offer.bankId))?.id, id);
    await assert.rejects(
      orders.fulfill({ ...payment, paymentRef: randomUUID() }),
      /Conflicting/,
    );
    const second = await checkout(uid);
    await assert.rejects(
      orders.fulfill({ ...second, paymentRef: payment.paymentRef }),
      /already recorded/,
    );
    assert.equal((await reader.orders.get(second.orderId))?.status, "pending");
    assert.equal((await purchases.list(uid)).length, 1);
  },
);

integration(
  "recovery binds the recipient, limits attempts and expires without changing ownership",
  async () => {
    const { orders, checkout, reader, recovery, advance } = fixture();
    const ownerUid = randomUUID();
    const { purchaseId } = await orders.fulfill(await checkout(ownerUid));
    const request = { purchaseId, ownerUid, targetUid: randomUUID() };
    const code = await recovery.issue(request);
    assert.ok(code);
    assert.match(code, /^\d{8}$/);
    const stored = await reader.recoveryCodes.get(purchaseId);
    assert.ok(stored);
    assert.notEqual(stored.codeHash, code);
    assert.equal(await recovery.issue(request), null);
    assert.equal(
      await recovery.confirm({ ...request, targetUid: randomUUID() }, code),
      "invalid",
    );
    assert.equal((await reader.recoveryCodes.get(purchaseId))?.attempts, 0);
    for (let i = 0; i < 5; i++)
      assert.equal(await recovery.confirm(request, "incorrect"), "invalid");
    assert.equal((await reader.recoveryCodes.get(purchaseId))?.attempts, 5);
    assert.equal(await recovery.confirm(request, code), "invalid");
    advance(minute);
    const replacement = await recovery.issue(request);
    assert.ok(replacement);
    advance(10 * minute);
    assert.equal(await recovery.confirm(request, replacement), "invalid");
    assert.equal((await reader.purchases.getById(purchaseId))?.uid, ownerUid);
  },
);

integration(
  "recovery finds the purchase behind a paid checkout and the request behind a challenge",
  async () => {
    const { orders, checkout, recovery, advance } = fixture();
    const ownerUid = randomUUID(),
      targetUid = randomUUID();
    const payment = await checkout(ownerUid);
    assert.equal(
      await recovery.recoverable(payment.checkoutRef, offer.bankId, targetUid),
      null,
    );
    const { purchaseId } = await orders.fulfill(payment);
    const pending = await checkout(ownerUid);
    assert.deepEqual(
      await recovery.recoverable(payment.checkoutRef, offer.bankId, targetUid),
      { purchaseId, ownerUid },
    );
    for (const [reference, bankId, uid] of [
      [payment.checkoutRef, "otra", targetUid],
      [payment.checkoutRef, offer.bankId, ownerUid],
      [pending.checkoutRef, offer.bankId, targetUid],
    ])
      assert.equal(await recovery.recoverable(reference, bankId, uid), null);

    const requestId = randomUUID();
    assert.equal(await recovery.request(requestId), null);
    const request = { purchaseId, ownerUid, targetUid, requestId };
    assert.ok(await recovery.issue(request));
    assert.deepEqual(await recovery.request(requestId), request);

    advance(366 * day);
    assert.equal(
      await recovery.recoverable(payment.checkoutRef, offer.bankId, targetUid),
      null,
    );
  },
);

integration(
  "concurrent recovery consumes the challenge once and replaying payment cannot reverse it",
  async () => {
    const { orders, checkout, purchases, reader, recovery } = fixture();
    const ownerUid = randomUUID(),
      targetUid = randomUUID();
    const payment = await checkout(ownerUid);
    const { purchaseId } = await orders.fulfill(payment);
    const before = await purchases.activePremium(ownerUid, offer.bankId);
    const request = { purchaseId, ownerUid, targetUid };
    const code = await recovery.issue(request);
    assert.ok(code);
    const results = await Promise.all([
      recovery.confirm(request, code),
      recovery.confirm(request, code),
    ]);
    assert.deepEqual(results.sort(), ["invalid", "recovered"]);
    assert.ok((await reader.recoveryCodes.get(purchaseId))?.usedAt);
    assert.equal((await orders.fulfill(payment)).created, false);
    assert.deepEqual(await purchases.list(ownerUid), []);
    assert.deepEqual(
      await purchases.activePremium(targetUid, offer.bankId),
      before,
    );
  },
);

integration(
  "overlapping grants stay separate and refunds invalidate pending recovery",
  async () => {
    const { orders, checkout, purchases, accounts, recovery, advance } =
      fixture();
    const ownerUid = randomUUID(),
      targetUid = randomUUID();
    const payment = await checkout(ownerUid);
    const { purchaseId } = await orders.fulfill(payment);
    await orders.fulfill(await checkout(targetUid));
    const request = { purchaseId, ownerUid, targetUid };
    const code = await recovery.issue(request);
    assert.ok(code);
    assert.equal(await recovery.confirm(request, code), "review");
    assert.equal(
      await accounts.transferVerified(purchaseId, ownerUid, targetUid),
      "review",
    );
    assert.equal((await purchases.list(ownerUid)).length, 1);
    assert.equal((await purchases.list(targetUid)).length, 1);
    advance(minute);
    const next = { ...request, targetUid: randomUUID() };
    const nextCode = await recovery.issue(next);
    assert.ok(nextCode);
    await purchases.recordFullRefund(
      { provider: "stripe", paymentRef: payment.paymentRef },
      start + minute,
    );
    assert.equal(await recovery.confirm(next, nextCode), "invalid");
    assert.equal(
      await accounts.transferVerified(purchaseId, ownerUid, next.targetUid),
      "ineligible",
    );
  },
);

integration(
  "verified transfers invalidate outstanding codes and allow a safe retry",
  async () => {
    const { orders, checkout, accounts, reader, recovery } = fixture();
    const ownerUid = randomUUID(),
      targetUid = randomUUID();
    const { purchaseId } = await orders.fulfill(await checkout(ownerUid));
    await recovery.issue({ purchaseId, ownerUid, targetUid: randomUUID() });
    assert.equal(
      await accounts.transferVerified(purchaseId, randomUUID(), targetUid),
      "ineligible",
    );
    assert.equal(
      await accounts.transferVerified(purchaseId, ownerUid, targetUid),
      "transferred",
    );
    assert.equal(
      await accounts.transferVerified(purchaseId, ownerUid, targetUid),
      "already-owned",
    );
    assert.equal(await reader.recoveryCodes.get(purchaseId), null);
    assert.equal((await reader.purchases.getById(purchaseId))?.uid, targetUid);
  },
);

integration(
  "deletion disables the account, detaches paid and pending orders, clears sessions and cancels both sides of recovery",
  async () => {
    const {
      orders,
      checkout,
      sessions,
      accounts,
      auth,
      purchases,
      recovery,
      reader,
    } = fixture();
    const uid = auth.add(randomUUID()),
      other = randomUUID();
    const paid = await checkout(uid);
    const pending = await checkout(uid);
    const { purchaseId } = await orders.fulfill(paid);
    const incoming = await orders.fulfill(await checkout(other));
    const original = await purchases.activePremium(uid, offer.bankId);
    for (const bankId of [offer.bankId, "other"])
      await sessions.open({
        uid,
        bankId,
        deviceKey: bankId,
        device: { name: "Phone", kind: "phone", platform: "iOS" },
        expiresAt: start + minute,
      });
    await recovery.issue({
      purchaseId,
      ownerUid: uid,
      targetUid: randomUUID(),
    });
    await recovery.issue({
      purchaseId: incoming.purchaseId,
      ownerUid: other,
      targetUid: uid,
    });
    await accounts.deleteAccount(uid);
    assert.deepEqual(auth.calls, [
      `update ${uid} disabled=true`,
      `delete ${uid}`,
    ]);
    assert.equal(auth.users.has(uid), false);
    assert.deepEqual(await sessions.list(uid), []);
    for (const bankId of [offer.bankId, "other"])
      assert.deepEqual(await reader.accountSessions.sessions(uid, bankId), []);
    assert.deepEqual(await purchases.list(uid), []);
    assert.deepEqual(await reader.orders.list(uid), []);
    assert.equal((await reader.orders.get(paid.orderId))?.uid, null);
    assert.equal(await reader.recoveryCodes.get(purchaseId), null);
    assert.equal(await reader.recoveryCodes.get(incoming.purchaseId), null);
    assert.equal(
      (await reader.purchases.getById(incoming.purchaseId))?.uid,
      other,
    );
    const late = await orders.fulfill(pending);
    assert.equal((await reader.purchases.getById(late.purchaseId))?.uid, null);
    const restore = { purchaseId, ownerUid: null, targetUid: randomUUID() };
    const code = await recovery.issue(restore);
    assert.ok(code);
    assert.equal(await recovery.confirm(restore, code), "recovered");
    assert.deepEqual(
      await purchases.activePremium(restore.targetUid, offer.bankId),
      original,
    );
  },
);

integration(
  "deletion changes nothing in Firestore when Firebase Auth cannot disable the account",
  async () => {
    const { orders, checkout, accounts, auth, purchases } = fixture();
    const uid = randomUUID();
    await orders.fulfill(await checkout(uid));
    // The fake has no such user, so disabling it fails first.
    await assert.rejects(accounts.deleteAccount(uid), /user-not-found/);
    assert.deepEqual(auth.calls, [`update ${uid} disabled=true`]);
    assert.equal((await purchases.list(uid)).length, 1);
  },
);
