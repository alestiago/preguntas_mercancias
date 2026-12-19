import {
  createHash,
  createHmac,
  randomInt,
  timingSafeEqual,
} from "node:crypto";

/** The SHA-256 digest of `value`, in hex. */
export function sha256Hex(value: string) {
  return createHash("sha256").update(value).digest("hex");
}

/**
 * The SHA-256 digest of `parts` encoded as one JSON array, in hex. Parts
 * never run together: `("ab", "c")` and `("a", "bc")` differ.
 */
export function hashParts(...parts: unknown[]) {
  return sha256Hex(JSON.stringify(parts));
}

/** The HMAC-SHA-256 of `parts` encoded as one JSON array. */
export function hmacParts(secret: Buffer, ...parts: unknown[]) {
  return createHmac("sha256", secret).update(JSON.stringify(parts)).digest();
}

/** Compares secrets in constant time for strings of equal length. */
export function constantTimeEquals(left: string, right: string) {
  const a = Buffer.from(left);
  const b = Buffer.from(right);
  return a.length === b.length && timingSafeEqual(a, b);
}

/** `count` cryptographically random decimal digits, leading zeros included. */
export function randomDigits(count: number) {
  if (!Number.isInteger(count) || count < 1 || count > 14)
    throw new RangeError("Expected 1 to 14 digits");
  return randomInt(10 ** count)
    .toString()
    .padStart(count, "0");
}
