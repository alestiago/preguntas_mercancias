import { test } from "node:test";
import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { emulatorClient, Timestamp } from "@repasar/firebase-client";
import { SessionDevicesRepository } from "../src/index.ts";

const device = { name: "Browser", kind: "laptop", platform: "Chrome" } as const;
const start = Date.UTC(2026, 0, 1);
const hour = 3600000;
const integration = process.env.FIRESTORE_EMULATOR_HOST ? test : test.skip;

integration(
  "transactions admit just one competitor for the last slot and preserve replacement history",
  async () => {
    const uid = randomUUID();
    const stores = emulatorClient().sessionDevices;
    const repository = new SessionDevicesRepository(stores, () => start);
    const open = (key: string, replace?: string) =>
      repository.open(uid, key, device, start + hour, replace);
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
    assert.equal(await stores.reader.get(uid, missing), null);
    const replacement = await open(missing, first.session.id);
    assert.equal(replacement.status, "opened");
    assert.equal((await open("d", first.session.id)).status, "stale");
    assert.equal(
      await repository.recordActivity(uid, first.session.id),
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
    let time = start;
    const repository = new SessionDevicesRepository(
      emulatorClient().sessionDevices,
      () => time,
    );
    const first = await repository.open(uid, "a", device, time + hour);
    assert.equal(first.status, "opened");
    const id = first.session.id;
    time += 299999;
    assert.equal(await repository.recordActivity(uid, id), "throttled");
    assert.equal((await repository.list(uid))[0].lastActive, start);
    time++;
    assert.equal(await repository.recordActivity(randomUUID(), id), "inactive");
    assert.equal(await repository.recordActivity(uid, id), "updated");
    assert.equal((await repository.list(uid))[0].lastActive, time);
    time = start + hour;
    assert.equal(await repository.recordActivity(uid, id), "inactive");
    assert.equal((await repository.list(uid))[0].session, "expired");
    const second = await repository.open(uid, "a", device, time + hour);
    assert.equal(second.status, "opened");
    assert.notEqual(second.session.id, id);
    assert.equal(await repository.end(uid, id, "revoked"), "inactive");
    assert.equal(
      await repository.end(uid, second.session.id, "closed"),
      "updated",
    );
    assert.equal(
      await repository.recordActivity(uid, second.session.id),
      "inactive",
    );
    assert.deepEqual(await repository.list(uid), [
      {
        ...device,
        key: "a",
        session: "closed",
        firstSeen: start,
        lastActive: time,
      },
    ]);
  },
);

integration("invalid writes abort the entire transaction", async () => {
  const uid = randomUUID();
  const stores = emulatorClient().sessionDevices;
  await assert.rejects(
    stores.runTransaction(async (_, writer) => {
      writer.set(uid, "valid", {
        ...device,
        firstSeenAt: Timestamp.now(),
        lastActiveAt: Timestamp.now(),
        endedBy: null,
      });
      writer.set(uid, "a", {
        ...device,
        name: "",
        firstSeenAt: Timestamp.now(),
        lastActiveAt: Timestamp.now(),
        endedBy: null,
      });
    }),
    /name/,
  );
  assert.equal(await stores.reader.get(uid, "valid"), null);
});
