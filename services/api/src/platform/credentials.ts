import { createHash, createHmac, timingSafeEqual } from "node:crypto";

export const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");

export const mac = (secret: Buffer, ...parts: unknown[]) =>
  createHmac("sha256", secret)
    .update(JSON.stringify(parts))
    .digest("base64url");

/** Constant-time comparison for equal-length strings. */
export function matches(left: string, right: string) {
  const a = Buffer.from(left),
    b = Buffer.from(right);
  return a.length === b.length && timingSafeEqual(a, b);
}
