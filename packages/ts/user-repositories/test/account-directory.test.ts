import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { emulatorClient } from "@repasar/firebase-client";
import {
  AccountDirectoryRepository,
  AccountSessionsRepository,
} from "../src/index.ts";
import { FakeAuth } from "./fakes.ts";
import { integration } from "./support.ts";

const now = Date.UTC(2026, 11, 19);

function fixture() {
  const { stores } = emulatorClient();
  const auth = new FakeAuth();
  return {
    auth,
    sessions: new AccountSessionsRepository(stores, () => now),
    directory: new AccountDirectoryRepository(stores, auth, () => now),
  };
}

integration(
  "the directory pages through Auth users with their kind and every product's devices",
  async () => {
    const { auth, sessions, directory } = fixture();
    const guest = auth.add(randomUUID());
    const google = auth.add(randomUUID(), {
      displayName: "Lucía",
      email: randomUUID() + "@example.com",
      providerData: [{ providerId: "google.com" }],
      metadata: { creationTime: new Date(now).toUTCString() },
    });
    const email = auth.add(randomUUID(), { email: "e@example.com" });
    for (const bankId of ["mercancias", "scs_enfermero"])
      await sessions.open({
        uid: google,
        bankId,
        deviceKey: bankId,
        device: { name: "Phone", kind: "phone", platform: "iOS" },
        expiresAt: now + 60_000,
      });

    const first = await directory.list({ size: 2 });
    assert.deepEqual(
      first.accounts.map((account) => account.uid),
      [guest, google],
    );
    const [lost, lucia] = first.accounts;
    assert.deepEqual(
      { ...lost, devices: lost.devices.length },
      {
        uid: guest,
        displayName: null,
        email: null,
        kind: "guest",
        created: 0,
        devices: 0,
      },
    );
    assert.equal(lucia.displayName, "Lucía");
    assert.equal(lucia.kind, "google");
    assert.equal(lucia.created, now);
    assert.deepEqual(
      lucia.devices.map((device) => device.bankId).sort(),
      ["mercancias", "scs_enfermero"],
    );
    const second = await directory.list({ size: 2, cursor: first.next });
    assert.deepEqual(
      second.accounts.map((account) => [account.uid, account.kind]),
      [[email, "email"]],
    );
    assert.equal(second.next, undefined);
  },
);

integration(
  "lookups find one account by email or UID and nothing for a malformed UID",
  async () => {
    const { auth, directory } = fixture();
    const address = randomUUID() + "@example.com";
    const uid = auth.add(randomUUID(), { email: address });
    assert.deepEqual(
      (await directory.find(address)).map((account) => account.uid),
      [uid],
    );
    assert.deepEqual(
      (await directory.find(uid)).map((account) => account.uid),
      [uid],
    );
    assert.equal((await directory.get(uid))?.email, address);
    assert.deepEqual(await directory.find("missing@example.com"), []);
    assert.deepEqual(await directory.find(randomUUID()), []);
    assert.deepEqual(await directory.find("a/b"), []);
    assert.equal(await directory.get(""), null);
  },
);
