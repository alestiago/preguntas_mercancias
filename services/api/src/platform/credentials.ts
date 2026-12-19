import { hmacParts } from "@repasar/ts-kit/node";

/** A MAC of `parts` for tokens the API hands out, in base64url. */
export function mac(secret: Buffer, ...parts: unknown[]) {
  return hmacParts(secret, ...parts).toString("base64url");
}
