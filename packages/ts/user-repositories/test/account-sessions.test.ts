import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { emulatorClient, Timestamp } from "@repasar/firebase-client";
import { hour, minute } from "@repasar/ts-kit";
import { FakeClock } from "@repasar/ts-kit/testing";
import { AccountSessionsRepository } from "../src/index.ts";
import { integration } from "./support.ts";

const device = { name: "Browser", kind: "laptop", platform: "Chrome" } as const;
const bankId = "mercancias";
const start = Date.UTC(2026, 0, 1);

integration(
  "transactions admit just one competitor for the last slot and preserve replacement history",
  async () => {
    const uid = randomUUID();
    const { stores } = emulatorClient();
    const repository = new AccountSessionsRepository(stores, () => start);
    const request = (deviceKey: string) => ({
      uid,
      bankId,
      deviceKey,
      device,
      expiresAt: start + hour,
    });
    const open = (key: string, sessionId?: string) =>
      sessionId === undefined
        ? repository.open(request(key))
        : repository.replace({ ...request(key), sessionId });
    assert.deepEqual(await repository.list(uid), []);
    const first = await open("a");
    assert.equal(first.status, "opened");
    assert.deepEqual(await open("a"), { ...first, status: "reused" });
    const results = await Promise.all([open("b"), open("c")]);
    assert.deepEqual(results.map((item) => item.status).sort(), [
      "limit",
      "opened",
    ]);
    const missing = results[0].status === "limit" ? "b" : "c";
    const limit = results.find((item) => item.status === "limit");
    assert.deepEqual(
      limit?.status === "limit" &&
        limit.candidates.map((candidate) => candidate.name).sort(),
      ["Browser", "Browser"],
    );
    assert.equal(
      await stores.reader.accountSessions.device(uid, missing),
      null,
    );
    const replacement = await open(missing, first.session.id);
    assert.equal(replacement.status, "opened");
    assert.equal((await open("d", first.session.id)).status, "stale");
    assert.equal(
      await repository.recordActivity(uid, bankId, first.session.id),
      "inactive",
    );
    const history = await repository.list(uid);
    assert.equal(history.length, 3);
    assert.equal(history.filter((item) => item.session === "active").length, 2);
    assert.equal(history.find((item) => item.key === "a")?.session, "revoked");
    assert.equal(
      JSON.stringify(history).includes(replacement.session.id),
      false,
    );
  },
);

integration(
  "activity is account-scoped, throttled and blocked after expiry or logout",
  async () => {
    const uid = randomUUID();
    const clock = new FakeClock(start);
    const repository = new AccountSessionsRepository(
      emulatorClient().stores,
      clock.now,
    );
    const open = () =>
      repository.open({
        uid,
        bankId,
        deviceKey: "a",
        device,
        expiresAt: clock.time + hour,
      });
    const first = await open();
    assert.equal(first.status, "opened");
    const id = first.session.id;
    clock.advance(5 * minute - 1);
    assert.equal(await repository.recordActivity(uid, bankId, id), "throttled");
    assert.equal((await repository.list(uid))[0].lastActive, start);
    clock.advance(1);
    assert.equal(
      await repository.recordActivity(randomUUID(), bankId, id),
      "inactive",
    );
    assert.equal(await repository.recordActivity(uid, "other", id), "inactive");
    assert.equal(await repository.recordActivity(uid, bankId, id), "updated");
    assert.equal((await repository.list(uid))[0].lastActive, clock.time);
    clock.time = start + hour;
    assert.equal(await repository.recordActivity(uid, bankId, id), "inactive");
    assert.equal((await repository.list(uid))[0].session, "expired");
    const second = await open();
    assert.equal(second.status, "opened");
    assert.notEqual(second.session.id, id);
    assert.equal(await repository.end(uid, bankId, id, "revoked"), "inactive");
    assert.equal(
      await repository.end(uid, bankId, second.session.id, "closed"),
      "ended",
    );
    assert.equal(
      await repository.recordActivity(uid, bankId, second.session.id),
      "inactive",
    );
    assert.deepEqual(await repository.list(uid), [
      {
        ...device,
        key: "a",
        bankId,
        session: "closed",
        firstSeen: start,
        lastActive: clock.time,
      },
    ]);
  },
);

integration("invalid writes abort the entire transaction", async () => {
  const uid = randomUUID();
  const { stores } = emulatorClient();
  await assert.rejects(
    stores.runTransaction(async (_, writer) => {
      writer.accountSessions.setDevice(uid, "valid", {
        ...device,
        bankId,
        firstSeenAt: Timestamp.now(),
        lastActiveAt: Timestamp.now(),
        endedBy: null,
      });
      writer.accountSessions.setDevice(uid, "a", {
        ...device,
        bankId,
        name: "",
        firstSeenAt: Timestamp.now(),
        lastActiveAt: Timestamp.now(),
        endedBy: null,
      });
    }),
    /name/,
  );
  assert.equal(await stores.reader.accountSessions.device(uid, "valid"), null);
});

integration(
  "each product has its own limit, and a device stays in its product",
  async () => {
    const uid = randomUUID();
    const repository = new AccountSessionsRepository(
      emulatorClient().stores,
      () => start,
    );
    const open = (bank: string, deviceKey: string) =>
      repository.open({
        uid,
        bankId: bank,
        deviceKey,
        device,
        expiresAt: start + hour,
      });
    assert.equal((await open("mercancias", "m1")).status, "opened");
    assert.equal((await open("mercancias", "m2")).status, "opened");
    assert.equal((await open("mercancias", "m3")).status, "limit");
    const nursing = await open("scs_enfermero", "e1");
    assert.equal(nursing.status, "opened");
    assert.equal((await open("scs_enfermero", "e2")).status, "opened");
    await assert.rejects(open("scs_enfermero", "m1"), /another product/);
    assert.deepEqual(
      (await repository.activeSessions(uid, "mercancias")).map(
        (session) => session.deviceKey,
      ),
      ["m1", "m2"],
    );
    assert.deepEqual(
      (await repository.list(uid, "scs_enfermero"))
        .map((item) => item.key)
        .sort(),
      ["e1", "e2"],
    );
    const all = await repository.list(uid);
    assert.equal(all.length, 4);
    assert.ok(all.every((item) => item.session === "active"));
    assert.equal(
      nursing.status === "opened" &&
        (await repository.end(uid, "mercancias", nursing.session.id, "closed")),
      "inactive",
    );
  },
);
