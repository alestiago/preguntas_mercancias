import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { emulatorClient, type VerifiedPayment } from "@repasar/firebase-client";
import { day } from "@repasar/ts-kit";
import { FakeClock } from "@repasar/ts-kit/testing";
import { PurchasesRepository } from "../src/index.ts";
import { integration } from "./support.ts";

const paidAt = Date.UTC(2024, 0, 1);

function fixture() {
  const { stores } = emulatorClient();
  const clock = new FakeClock(paidAt);
  const repository = new PurchasesRepository(stores, clock.now);
  const payment: VerifiedPayment = {
    uid: randomUUID(),
    provider: "stripe",
    paymentRef: "charge/" + randomUUID(),
    orderId: randomUUID(),
    bankId: "mercancias",
    productId: "premium",
    amountMinor: 1999,
    currency: "EUR",
    paidAt,
  };
  return {
    stores,
    repository,
    payment,
    setTime: (time: number) => {
      clock.time = time;
    },
  };
}

integration(
  "concurrent delivery records a payment once and retries preserve its original term",
  async () => {
    const { repository, payment, stores, setTime } = fixture();
    const results = await Promise.all([
      repository.recordVerified(payment),
      repository.recordVerified(payment),
    ]);
    assert.equal(results.filter((result) => result.created).length, 1);
    assert.deepEqual(results[0].purchase, results[1].purchase);
    const original = results[0].purchase;
    assert.equal(original.expiresAt, paidAt + 365 * day);
    assert.equal(
      (await stores.reader.purchases.get(payment))?.orderId,
      payment.orderId,
    );
    assert.deepEqual(await repository.list(payment.uid), [original]);
    assert.ok(!("paymentRef" in original) && !("orderId" in original));
    setTime(paidAt - 1);
    assert.equal(
      await repository.activePremium(payment.uid, payment.bankId),
      null,
    );
    setTime(original.expiresAt - 1);
    assert.deepEqual(
      await repository.activePremium(payment.uid, payment.bankId),
      original,
    );
    assert.equal(await repository.activePremium(payment.uid, "other"), null);
    setTime(original.expiresAt);
    assert.deepEqual(await repository.recordVerified(payment), {
      created: false,
      purchase: original,
    });
    assert.equal(
      await repository.activePremium(payment.uid, payment.bankId),
      null,
    );
  },
);

integration(
  "one owner wins a race and conflicting retries cannot change the purchase",
  async () => {
    const { repository, payment, stores } = fixture();
    const other = { ...payment, uid: randomUUID() };
    const results = await Promise.allSettled([
      repository.recordVerified(payment),
      repository.recordVerified(other),
    ]);
    assert.equal(
      results.filter((result) => result.status === "fulfilled").length,
      1,
    );
    const [winner, loser] =
      results[0].status === "fulfilled" ? [payment, other] : [other, payment];
    assert.deepEqual(await repository.list(loser.uid), []);
    assert.equal((await stores.reader.purchases.get(payment))?.uid, winner.uid);
    for (const change of [
      { uid: loser.uid },
      { amountMinor: 100 },
      { currency: "USD" },
      { bankId: "other" },
      { paidAt: paidAt + 10 },
      { orderId: null },
    ]) {
      await assert.rejects(
        repository.recordVerified({ ...winner, ...change }),
        /conflicts/,
      );
    }
    assert.equal((await repository.list(winner.uid)).length, 1);
  },
);

integration(
  "refunds affect only their payment and a replay cannot revive a refunded grant",
  async () => {
    const { repository, payment, setTime } = fixture();
    await assert.rejects(
      repository.recordFullRefund(payment, paidAt + day),
      /not been recorded/,
    );
    const first = (await repository.recordVerified(payment)).purchase;
    const other = {
      ...payment,
      provider: "play_store" as const,
      orderId: null,
      paidAt: paidAt + day,
    };
    const second = (await repository.recordVerified(other)).purchase;
    setTime(paidAt + 3 * day);
    assert.deepEqual(await repository.list(payment.uid), [second, first]);
    await assert.rejects(
      repository.recordFullRefund(other, paidAt),
      /Refund before payment/,
    );
    assert.deepEqual(
      await repository.activePremium(payment.uid, payment.bankId),
      second,
    );
    const refunded = await repository.recordFullRefund(other, paidAt + 2 * day);
    assert.equal(refunded.refundedAt, paidAt + 2 * day);
    assert.deepEqual(
      await repository.recordFullRefund(other, paidAt + 3 * day),
      refunded,
    );
    assert.deepEqual(
      (await repository.recordVerified(other)).purchase,
      refunded,
    );
    assert.deepEqual(
      await repository.activePremium(payment.uid, payment.bankId),
      first,
    );
    await repository.recordFullRefund(payment, paidAt + 3 * day);
    assert.equal(
      await repository.activePremium(payment.uid, payment.bankId),
      null,
    );
    assert.equal((await repository.list(payment.uid)).length, 2);
  },
);

integration(
  "one account holds Premium in several banks, each with its latest term",
  async () => {
    const { repository, payment, setTime } = fixture();
    const record = (bankId: string, days: number) =>
      repository.recordVerified({
        ...payment,
        bankId,
        paymentRef: "charge/" + randomUUID(),
        orderId: randomUUID(),
        paidAt: paidAt + days * day,
      });
    await record("mercancias", 0);
    const latest = (await record("mercancias", 30)).purchase;
    const nursing = (await record("scs_enfermero", 10)).purchase;
    setTime(paidAt + 40 * day);
    assert.deepEqual(await repository.activePremiums(payment.uid), [
      latest,
      nursing,
    ]);
    assert.deepEqual(
      await repository.activePremiums(payment.uid, "scs_enfermero"),
      [nursing],
    );
    assert.deepEqual(
      await repository.activePremium(payment.uid, "mercancias"),
      latest,
    );
    setTime(nursing.expiresAt);
    assert.deepEqual(await repository.activePremiums(payment.uid), [latest]);
  },
);
