import assert from "node:assert/strict";
import { test } from "node:test";
import { parseWebPrices } from "../src/platform/payments/web-prices.js";

const prices = (url: string) =>
  JSON.stringify({
    mercancias: { eurCents: 3000, successUrl: url, cancelUrl: url },
  });

test("prices need HTTPS return URLs outside local emulator mode", () => {
  assert.deepEqual(parseWebPrices(prices("https://mercancias.repasar.es/")), {
    mercancias: {
      amountMinor: 3000,
      successUrl: "https://mercancias.repasar.es/",
      cancelUrl: "https://mercancias.repasar.es/",
    },
  });
  assert.throws(() => parseWebPrices(prices("http://localhost:5111/")));
});

test("local emulator mode also accepts loopback HTTP return URLs", () => {
  for (const url of ["http://localhost:5111/", "http://127.0.0.1:5111/"])
    assert.equal(parseWebPrices(prices(url), true).mercancias?.successUrl, url);
  assert.throws(() => parseWebPrices(prices("http://example.com/"), true));
});

test("prices name catalog banks and at least one", () => {
  assert.throws(() =>
    parseWebPrices(
      JSON.stringify({ other: JSON.parse(prices("https://a.es/")).mercancias }),
    ),
  );
  assert.throws(() => parseWebPrices("{}"));
});
