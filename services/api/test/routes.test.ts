import assert from "node:assert/strict";
import { after, test } from "node:test";

import { createServer } from "../src/app.js";

const server = await createServer();
after(() => server.close());

const services = {
  "sessions.v1.SessionsService": ["Open", "Replace", "Current", "List", "Revoke"],
  "entitlements.v1.EntitlementsService": ["GetEntitlements"],
  "billing.v1.BillingService": ["GetOffer", "CreateCheckout"],
};

for (const [service, methods] of Object.entries(services)) {
  for (const method of methods) {
    const url = `/repasar.api.services.${service}/${method}`;
    test(url, async () => {
      const response = await server.inject({
        method: "POST",
        url,
        headers: { "connect-protocol-version": "1" },
        payload: {},
      });

      assert.equal(response.statusCode, 200, response.body);
      assert.deepEqual(response.json(), {});
      assert.equal(response.headers["set-cookie"], undefined);
    });
  }
}

test("GET /health", async () => {
  const response = await server.inject({ method: "GET", url: "/health" });
  assert.equal(response.statusCode, 200);
  assert.deepEqual(response.json(), {});
});

test("POST /webhooks/stripe does not acknowledge events", async () => {
  const response = await server.inject({
    method: "POST",
    url: "/webhooks/stripe",
    payload: {},
  });
  assert.equal(response.statusCode, 501);
  assert.equal(response.body, "");
});
