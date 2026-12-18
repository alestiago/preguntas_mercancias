import {
  Code,
  ConnectError,
  createContextKey,
  type HandlerContext,
  type Interceptor,
} from "@connectrpc/connect";
import { uidSchema, type AccountSession } from "@repasar/firebase-client";
import { SessionsService } from "../../gen/repasar/api/services/sessions/v1/service_pb.js";
import { BillingService } from "../../gen/repasar/api/services/billing/v1/service_pb.js";
import { isBank, type BankId } from "./catalog.js";
import { readSessionCookie } from "./cookie.js";
import { hash, matches } from "./credentials.js";
import { unauthenticated } from "./errors.js";
import type { Runtime } from "./runtime.js";

type Principal = {
  uid: string;
  /** The product the session belongs to. */
  bankId: BankId;
  session: AccountSession;
  /** The product's unexpired sessions for this account when the request arrived. */
  slots: AccountSession[];
};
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
  const claims = await runtime.auth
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
  const match = readSessionCookie(headers)?.match(
    /^([\w-]{1,684})\.([a-z0-9_-]{1,128})\.([\w-]{43})$/,
  );
  if (!match) unauthenticated();
  const uid = Buffer.from(match[1], "base64url").toString("utf8");
  const bankId = match[2];
  if (!uidSchema.safeParse(uid).success || !isBank(bankId)) unauthenticated();
  const slots = await runtime.sessions.activeSessions(uid, bankId);
  const digest = hash(match[3]);
  const session = slots.find(
    (slot) => slot.credentialHash && matches(slot.credentialHash, digest),
  );
  if (!session?.authenticatedAt) unauthenticated();
  const user = await runtime.auth.getUser(uid).catch(() => unauthenticated());
  if (
    user.disabled ||
    (user.tokensValidAfterTime &&
      Date.parse(user.tokensValidAfterTime) >
        session.authenticatedAt.toMillis())
  )
    unauthenticated();
  return { uid, bankId, session, slots };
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
