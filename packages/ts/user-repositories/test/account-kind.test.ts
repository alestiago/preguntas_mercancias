import { test } from "node:test";
import assert from "node:assert/strict";
import { accountKind } from "../src/index.ts";

test("only an account without any linked identity is a guest", () => {
  assert.equal(accountKind({ providerData: [] }), "guest");
  assert.equal(
    accountKind({
      email: "a@example.com",
      providerData: [{ providerId: "google.com" }, { providerId: "password" }],
    }),
    "google",
  );
  for (const user of [
    { email: "a@example.com", providerData: [] },
    { phoneNumber: "+34600000000", providerData: [] },
    { providerData: [{ providerId: "password" }] },
  ])
    assert.equal(accountKind(user), "email");
});
