import { createHash, createHmac, timingSafeEqual } from "node:crypto";
import {
  Code,
  ConnectError,
  createContextKey,
  type HandlerContext,
  type Interceptor,
} from "@connectrpc/connect";
import { uidSchema, type Session } from "@repasar/firebase-client";
import { SessionsService } from "../../gen/repasar/api/services/sessions/v1/service_pb.js";
import { BillingService } from "../../gen/repasar/api/services/billing/v1/service_pb.js";
import type { Runtime } from "./runtime.js";

export const cookieName = "__Host-repasar";
export const cookieFlags = "Path=/; Secure; HttpOnly; SameSite=Lax";
export const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");
export const mac = (runtime: Runtime, ...parts: unknown[]) =>
  createHmac("sha256", runtime.secret)
    .update(JSON.stringify(parts))
    .digest("base64url");
export function matches(left: string, right: string) {
  const a = Buffer.from(left),
    b = Buffer.from(right);
  return a.length === b.length && timingSafeEqual(a, b);
}
export function invalid(message: string): never {
  throw new ConnectError(message, Code.InvalidArgument);
}
export function unavailable(): never {
  throw new ConnectError("Service is not configured", Code.Unavailable);
}
export function unauthenticated(): never {
  throw new ConnectError("Sign in again", Code.Unauthenticated);
}

type Principal = { uid: string; session: Session; slots: Session[] };
const principal = createContextKey<Principal | undefined>(undefined);
export function current(context: HandlerContext) {
  return context.values.get(principal) ?? unauthenticated();
}

export async function freshIdentity(
  runtime: Runtime,
  context: HandlerContext,
  header = "authorization",
) {
  const token = context.requestHeader
    .get(header)
    ?.match(/^Bearer ([^\s]+)$/i)?.[1];
  if (!token) unauthenticated();
  const claims = await runtime.firebase.auth
    .verifyIdToken(token, true)
    .catch(() => unauthenticated());
  const authenticatedAt = claims.auth_time * 1000;
  const age = runtime.clock() - authenticatedAt;
  if (!Number.isFinite(age) || age < -30000 || age > 300000) unauthenticated();
  return { uid: claims.uid, authenticatedAt };
}

async function authenticate(
  runtime: Runtime,
  headers: Headers,
): Promise<Principal> {
  const cookie = headers
    .get("cookie")
    ?.split(/;\s*/)
    .find((value) => value.startsWith(cookieName + "="))
    ?.slice(cookieName.length + 1);
  const match = cookie?.match(/^([\w-]{1,684})\.([\w-]{43})$/);
  if (!match) unauthenticated();
  const uid = Buffer.from(match[1], "base64url").toString("utf8");
  if (!uidSchema.safeParse(uid).success) unauthenticated();
  const slots = (
    await runtime.firebase.sessionDevices.reader.sessions(uid)
  ).filter((slot) => slot.expiresAt.toMillis() > runtime.clock());
  const digest = hash(match[2]);
  const session = slots.find(
    (slot) => slot.credentialHash && matches(slot.credentialHash, digest),
  );
  if (!session?.authenticatedAt) unauthenticated();
  const user = await runtime.firebase.auth
    .getUser(uid)
    .catch(() => unauthenticated());
  if (
    user.disabled ||
    (user.tokensValidAfterTime &&
      Date.parse(user.tokensValidAfterTime) >
        session.authenticatedAt.toMillis())
  )
    unauthenticated();
  return { uid, session, slots };
}

// Deny new methods by default. Open and Replace verify a fresh Firebase token themselves.
export function guard(runtime: Runtime): Interceptor {
  return (next) => async (request) => {
    try {
      const origin = request.header.get("origin");
      if (
        (origin && !runtime.origins.includes(origin)) ||
        request.header.get("connect-protocol-version") !== "1"
      )
        throw new ConnectError("Forbidden request", Code.PermissionDenied);
      const method = request.method;
      if (
        method !== SessionsService.method.open &&
        method !== SessionsService.method.replace &&
        method !== BillingService.method.getOffer
      ) {
        request.contextValues.set(
          principal,
          await authenticate(runtime, request.header),
        );
      }
      const response = await next(request);
      response.header.set("cache-control", "no-store");
      return response;
    } catch (error) {
      if (error instanceof ConnectError) throw error;
      throw new ConnectError("Operation failed", Code.Internal);
    }
  };
}
