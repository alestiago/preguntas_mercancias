import { test } from "node:test";
import assert from "node:assert/strict";
import { fakeDirectory } from "../src/features/users/fakes.ts";
import { relativeTime } from "../src/features/users/format.ts";
import {
  matches,
  mostRecentFirst,
  recentlyActive,
  sessionLimit,
} from "../src/features/users/model.ts";

const now = Date.UTC(2026, 11, 17, 15, 30);
const accounts = fakeDirectory(now);
const [user] = accounts;

test("search supports email, UID and unaccented names, including accounts without email", () => {
  for (const search of [" LUCIA MARTIN ", user.uid, user.email!]) {
    assert.deepEqual(
      accounts.filter((account) => matches(account, search)),
      [user],
    );
  }
  assert.equal(
    accounts.filter((account) => matches(account, "invitado")).length,
    1,
  );
  assert.equal(matches(user, "unknown"), false);
});

test("signed-in devices can be idle and revoked devices cannot be recently active", () => {
  const device = user.devices[0];
  assert.equal(recentlyActive(device, now), true);
  assert.equal(recentlyActive(device, device.lastActive + 600000), false);
  assert.equal(recentlyActive({ ...device, session: "revoked" }, now), false);
  // The limit applies to each product: a second product's phone is extra.
  const active = (bankId: string) =>
    user.devices.filter(
      (device) => device.session === "active" && device.bankId === bankId,
    ).length;
  assert.equal(active("mercancias"), sessionLimit);
  assert.equal(active("scs_enfermero"), 1);
  assert.ok(user.devices.length > sessionLimit);
});

test("device history sorts by activity and includes signed-out sessions", () => {
  const sorted = user.devices.toReversed().sort(mostRecentFirst);
  assert.deepEqual(
    sorted.map((device) => relativeTime(device.lastActive, now)),
    ["Hace 2 min", "Hace 3 h", "Hace 4 h", "Hace 3 días", "Hace 12 días"],
  );
  assert.equal(sorted.at(-1)?.session, "revoked");
});
