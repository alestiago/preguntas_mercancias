import test from "node:test";
import assert from "node:assert/strict";
import { generateKeyPairSync, sign } from "node:crypto";
import { dataSource } from "../src/lib/server/environment.ts";
import { authenticateStaff } from "../src/lib/server/staff.ts";

const env = {
  NODE_ENV: "production",
  REPASAR_ADMIN_MODE: "real",
  IAP_AUDIENCE: "/projects/123/locations/europe-west1/services/admin",
} as const;
const { privateKey, publicKey } = generateKeyPairSync("ec", {
  namedCurve: "prime256v1",
});
const keys = async () => ({
  test: publicKey.export({ format: "pem", type: "spki" }).toString(),
});
const now = Math.floor(Date.now() / 1000);
function token(changes: Record<string, unknown> = {}) {
  const part = (value: unknown) =>
    Buffer.from(JSON.stringify(value)).toString("base64url");
  const input =
    part({ alg: "ES256", kid: "test" }) +
    "." +
    part({
      sub: "123",
      email: "staff@example.com",
      iss: "https://cloud.google.com/iap",
      aud: env.IAP_AUDIENCE,
      iat: now - 5,
      exp: now + 300,
      ...changes,
    });
  return (
    input +
    "." +
    sign("sha256", Buffer.from(input), {
      key: privateKey,
      dsaEncoding: "ieee-p1363",
    }).toString("base64url")
  );
}

test("only an explicit local development session can use fake staff", async () => {
  const fake = { NODE_ENV: "development", REPASAR_ADMIN_MODE: "fake" } as const;
  assert.equal((await authenticateStaff(fake, null))?.provider, "local");
  assert.equal(
    (await authenticateStaff({ ...fake, REPASAR_ADMIN_DATA: "emulator" }, null))
      ?.provider,
    "local",
  );
  for (const settings of [
    { ...fake, K_SERVICE: "admin" },
    { ...fake, NODE_ENV: "production" as const },
    { ...fake, REPASAR_ADMIN_MODE: "real" },
    { NODE_ENV: "development" as const },
  ]) {
    assert.equal(await authenticateStaff(settings, null), null);
  }
});
test("accepts the signed IAP identity only for the configured Cloud Run audience", async () => {
  assert.deepEqual(await authenticateStaff(env, token(), keys), {
    subject: "123",
    email: "staff@example.com",
    provider: "iap",
  });
  for (const jwt of [
    null,
    "invalid",
    token({ aud: "other" }),
    token({ iss: "other" }),
    token({ sub: "" }),
    token({ email: null }),
    token({ exp: now - 1 }),
    token({ iat: now + 120 }),
    token({ exp: now + 7200 }),
    token().slice(0, -6) + "aaaaaa",
  ]) {
    assert.equal(await authenticateStaff(env, jwt, keys), null);
  }
  assert.equal(
    await authenticateStaff({ ...env, IAP_AUDIENCE: "" }, token(), keys),
    null,
  );
  assert.equal(
    await authenticateStaff(env, token(), async () => {
      throw new Error("unavailable");
    }),
    null,
  );
});

test("real mode always reads Firebase and fake mode reads the emulators only on request", () => {
  assert.equal(dataSource({ REPASAR_ADMIN_MODE: "fake" }), "fixtures");
  assert.equal(
    dataSource({ REPASAR_ADMIN_MODE: "fake", REPASAR_ADMIN_DATA: "emulator" }),
    "emulator",
  );
  assert.equal(
    dataSource({ REPASAR_ADMIN_MODE: "real", REPASAR_ADMIN_DATA: "emulator" }),
    "firebase",
  );
});
