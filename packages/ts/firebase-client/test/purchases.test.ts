import { test } from "node:test";
import assert from "node:assert/strict";
import {
  Timestamp,
  purchaseSchema,
  purchaseId,
  verifiedPaymentSchema,
} from "../src/index.ts";

const payment = {
  uid: "guest",
  provider: "stripe",
  paymentRef: "payment/1",
  orderId: "order-1",
  bankId: "mercancias",
  productId: "premium",
  amountMinor: 1999,
  currency: "EUR",
  paidAt: 1000,
} as const;

test("payment identity is stable across accounts and scoped to the provider", () => {
  assert.match(purchaseId(payment), /^[a-f0-9]{64}$/);
  const otherOwner = { ...payment, uid: "other" };
  assert.equal(purchaseId(payment), purchaseId(otherOwner));
  assert.notEqual(
    purchaseId(payment),
    purchaseId({ ...payment, provider: "app_store" }),
  );
});

test("rejects malformed or sensitive purchase data", () => {
  assert.deepEqual(verifiedPaymentSchema.parse(payment), payment);
  for (const changes of [
    { uid: null },
    { uid: "bad/path" },
    { orderId: "" },
    { paymentRef: " " },
    { provider: "unknown" },
    { amountMinor: -10 },
    { amountMinor: 1.5 },
    { currency: "euros" },
    { bankId: "" },
    { productId: "unknown" },
    { paidAt: NaN },
    { expiresAt: 100000 },
    { receiptEmail: "guest@example.com" },
    { receipt: "signed receipt" },
  ]) {
    assert.equal(
      verifiedPaymentSchema.safeParse({ ...payment, ...changes }).success,
      false,
    );
  }
});

test("document timestamps are native, chronological and survive detachment", () => {
  const record = {
    ...payment,
    uid: null,
    paidAt: Timestamp.fromMillis(1000),
    expiresAt: Timestamp.fromMillis(2000),
    refundedAt: null,
  };
  assert.deepEqual(purchaseSchema.parse(record), record);
  for (const changes of [
    { paidAt: 1000 },
    { expiresAt: record.paidAt },
    { refundedAt: Timestamp.fromMillis(999) },
  ]) {
    assert.equal(
      purchaseSchema.safeParse({ ...record, ...changes }).success,
      false,
    );
  }
});
