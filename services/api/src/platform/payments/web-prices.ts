import { z } from "zod";
import { bankIds, type WebPrices } from "@repasar/user-repositories";

/** Checkout return URLs: HTTPS, or loopback HTTP in local emulator mode. */
function returnUrl(local: boolean) {
  return z.url().refine((value) => {
    const url = new URL(value);
    return (
      url.protocol === "https:" ||
      (local &&
        url.protocol === "http:" &&
        ["localhost", "127.0.0.1"].includes(url.hostname))
    );
  }, "Expected an HTTPS URL");
}

function webPricesSchema(local: boolean) {
  return (
    z
      // Each key must be a catalog bank. Banks left out are not on sale.
      .partialRecord(
        z.enum(bankIds),
        z.strictObject({
          eurCents: z.int().positive().max(99999999),
          successUrl: returnUrl(local),
          cancelUrl: returnUrl(local),
        }),
      )
      .refine((prices) => Object.keys(prices).length > 0, "Expected a price")
  );
}

/**
 * The web prices in `PREMIUM_OFFERS`, which is JSON:
 * `{"<bank>": {"eurCents", "successUrl", "cancelUrl"}}`.
 * `local` also accepts `http://localhost` return URLs, for the emulators.
 */
export function parseWebPrices(
  json: string | undefined,
  local = false,
): WebPrices {
  const parsed = webPricesSchema(local).parse(JSON.parse(json ?? ""));
  return Object.fromEntries(
    Object.entries(parsed).map(([bankId, price]) => [
      bankId,
      {
        amountMinor: price.eurCents,
        successUrl: price.successUrl,
        cancelUrl: price.cancelUrl,
      },
    ]),
  );
}
