import assert from "node:assert/strict";
import { test } from "node:test";
import { randomUUID } from "node:crypto";
import {
  deviceSchema,
  deviceKeySchema,
  uidSchema,
  slotsSchema,
  Timestamp,
} from "../src/index.ts";

test("rejects nested paths and reserved Firestore IDs", () => {
  for (const id of ["", ".", "..", "a/b", "__reserved__", "a".repeat(129)]) {
    for (const schema of [uidSchema, deviceKeySchema])
      assert.equal(schema.safeParse(id).success, false);
  }
});

test("validates real timestamps, chronology, metadata and unknown fields", () => {
  const device = {
    name: " iPad ",
    platform: "Safari",
    kind: "tablet",
    bankId: "mercancias",
    firstSeenAt: Timestamp.fromMillis(5),
    lastActiveAt: Timestamp.fromMillis(6),
    endedBy: null,
  };
  assert.equal(deviceSchema.parse(device).name, "iPad");
  for (const change of [
    { name: " " },
    { kind: "unknown" },
    { firstSeenAt: 7 },
    { lastActiveAt: Timestamp.fromMillis(4) },
    { token: "sensitive" },
    { bankId: "Mercancías" },
    { bankId: undefined },
  ]) {
    assert.equal(
      deviceSchema.safeParse({ ...device, ...change }).success,
      false,
    );
  }
});

test("a session ID or device may only occupy one slot", () => {
  const session = {
    id: randomUUID(),
    deviceKey: "a",
    expiresAt: Timestamp.now(),
  };
  for (const other of [
    { ...session, id: randomUUID() },
    { ...session, deviceKey: "b" },
  ]) {
    assert.equal(
      slotsSchema.safeParse({ sessions: [session, other] }).success,
      false,
    );
  }
});

test("the stored slot index cannot exceed two devices", () => {
  const sessions = ["a", "b", "c"].map((deviceKey) => ({
    deviceKey,
    id: randomUUID(),
    expiresAt: Timestamp.now(),
  }));
  assert.equal(slotsSchema.safeParse({ sessions }).success, false);
});
