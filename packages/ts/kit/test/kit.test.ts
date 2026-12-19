import assert from "node:assert/strict";
import { test } from "node:test";
import { day, hour, isUnixMillis, minute, unique } from "../src/index.ts";
import {
  constantTimeEquals,
  hashParts,
  hmacParts,
  randomDigits,
  sha256Hex,
} from "../src/node.ts";
import { FakeClock } from "../src/testing.ts";

test("durations build on each other", () => {
  assert.equal(minute, 60_000);
  assert.equal(hour, 3_600_000);
  assert.equal(day, 86_400_000);
});

test("Unix milliseconds are non-negative safe integers", () => {
  assert.equal(isUnixMillis(Date.UTC(2026, 0, 1)), true);
  assert.equal(isUnixMillis(0), true);
  for (const value of [-1, 1.5, Number.NaN, Number.MAX_SAFE_INTEGER + 1])
    assert.equal(isUnixMillis(value), false);
});

test("unique keeps the first of each value in order", () => {
  assert.deepEqual(unique(["b", "a", "b", "c", "a"]), ["b", "a", "c"]);
});

test("hashed parts never run together and match a plain hash of their JSON", () => {
  assert.notEqual(hashParts("ab", "c"), hashParts("a", "bc"));
  assert.equal(hashParts("a", 1), sha256Hex('["a",1]'));
  assert.match(hashParts("a"), /^[a-f0-9]{64}$/);
  assert.equal(
    sha256Hex("abc"),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  );
});

test("an HMAC depends on the secret and on every part", () => {
  const secret = Buffer.alloc(32, 1);
  const mac = hmacParts(secret, "a", 1);
  assert.equal(mac.length, 32);
  assert.deepEqual(hmacParts(secret, "a", 1), mac);
  assert.notDeepEqual(hmacParts(Buffer.alloc(32, 2), "a", 1), mac);
  assert.notDeepEqual(hmacParts(secret, "a", 2), mac);
});

test("constant-time comparison answers like equality", () => {
  assert.equal(constantTimeEquals("secret", "secret"), true);
  assert.equal(constantTimeEquals("secret", "secreT"), false);
  assert.equal(constantTimeEquals("secret", "secrets"), false);
});

test("random digits keep leading zeros", () => {
  for (let i = 0; i < 50; i++) assert.match(randomDigits(8), /^\d{8}$/);
  assert.throws(() => randomDigits(0));
  assert.throws(() => randomDigits(15));
});

test("a fake clock moves only when told", () => {
  const clock = new FakeClock(1000);
  const { now } = clock;
  assert.equal(now(), 1000);
  clock.advance(minute);
  assert.equal(now(), 1000 + minute);
  clock.time = 5;
  assert.equal(now(), 5);
});
