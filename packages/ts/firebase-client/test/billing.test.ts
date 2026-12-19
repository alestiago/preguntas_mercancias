import { randomUUID } from "node:crypto";
import { test } from "node:test";
import assert from "node:assert/strict";
import {
  orderId,
  orderSchema,
  settlementSchema,
  recoveryCodeSchema,
  Timestamp,
} from "../src/index.ts";

const createdAt = Timestamp.fromMillis(1000);
const purchaseId = "a".repeat(64);

test("orders require a canonical price and a consistent settlement state", () => {
  const offer = {
    bankId: "mercancias",
    productId: "premium",
    amountMinor: 1999,
    currency: "EUR",
  };
  const order = {
    ...offer,
    id: orderId({ uid: "guest", requestId: randomUUID() }),
    uid: "guest",
    createdAt,
    checkoutRef: null,
    status: "pending",
    purchaseId: null,
  };
  assert.ok(orderSchema.safeParse(order).success);
  assert.ok(
    orderSchema.safeParse({
      ...order,
      uid: null,
      checkoutRef: "cs",
      status: "paid",
      purchaseId,
    }).success,
  );
  for (const change of [
    { id: "bad/id" },
    { id: randomUUID() },
    { amountMinor: 1.2 },
    { currency: "euros" },
    { purchaseId },
    { status: "paid" },
    { status: "paid", purchaseId },
    { receiptEmail: "private" },
  ]) {
    assert.equal(orderSchema.safeParse({ ...order, ...change }).success, false);
  }
  const settlement = {
    ...offer,
    orderId: order.id,
    checkoutRef: "cs",
    paymentRef: "pi",
    paidAt: 1000,
  };
  assert.ok(settlementSchema.safeParse(settlement).success);
  assert.equal(
    settlementSchema.safeParse({ ...settlement, uid: "another" }).success,
    false,
  );
});

test("recovery documents enforce the attempt limit, time window and hash shape", () => {
  const code = {
    purchaseId,
    ownerUid: null,
    targetUid: "guest",
    codeHash: "f".repeat(64),
    issuedAt: createdAt,
    expiresAt: Timestamp.fromMillis(2000),
    attempts: 0,
    usedAt: null,
  };
  assert.ok(recoveryCodeSchema.safeParse(code).success);
  for (const change of [
    { ownerUid: "guest" },
    { code: "12345678" },
    { codeHash: "12345678" },
    { attempts: 6 },
    { attempts: -1 },
    { expiresAt: createdAt },
    { usedAt: code.expiresAt },
  ]) {
    assert.equal(
      recoveryCodeSchema.safeParse({ ...code, ...change }).success,
      false,
    );
  }
});

test("an order ID is the same for a retried request and differs between accounts", () => {
  const requestId = randomUUID();
  const id = orderId({ uid: "guest", requestId });
  assert.match(id, /^[a-f0-9]{64}$/);
  assert.equal(orderId({ uid: "guest", requestId }), id);
  assert.notEqual(orderId({ uid: "other", requestId }), id);
  assert.notEqual(orderId({ uid: "guest", requestId: randomUUID() }), id);
  assert.throws(() => orderId({ uid: "bad/uid", requestId }));
});
