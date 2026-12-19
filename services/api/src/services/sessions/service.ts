import { randomBytes } from "node:crypto";
import {
  Code,
  ConnectError,
  type HandlerContext,
  type ServiceImpl,
} from "@connectrpc/connect";
import {
  deviceInfoSchema,
  type AccountSession,
} from "@repasar/firebase-client";
import { day, isUnixMillis } from "@repasar/ts-kit";
import {
  constantTimeEquals,
  hashParts,
  sha256Hex,
} from "@repasar/ts-kit/node";
import {
  accountSessionLimit,
  isBankId,
  type OpenAccountSessionResult,
} from "@repasar/user-repositories";
import { z } from "zod";
import type { SessionsService } from "../../../gen/repasar/api/services/sessions/v1/service_pb.js";
import {
  type Device,
  DeviceKind,
  SessionStatus,
} from "../../../gen/repasar/api/services/sessions/v1/types_pb.js";
import { current, freshIdentity } from "../../platform/auth.js";
import { clearSessionCookie, setSessionCookie } from "../../platform/cookie.js";
import { mac } from "../../platform/credentials.js";
import { invalid, unauthenticated } from "../../platform/errors.js";
import type { Runtime } from "../../platform/runtime.js";

const kinds = {
  phone: DeviceKind.PHONE,
  tablet: DeviceKind.TABLET,
  laptop: DeviceKind.LAPTOP,
  desktop: DeviceKind.DESKTOP,
};
const states = {
  active: SessionStatus.ACTIVE,
  revoked: SessionStatus.REVOKED,
  expired: SessionStatus.EXPIRED,
  closed: SessionStatus.CLOSED,
};
const duration = 30 * day;
const handle = (session: AccountSession) => sha256Hex(session.id);
function describe(uid: string, bankId: string, session: AccountSession) {
  return {
    uid,
    bankId,
    handle: handle(session),
    expiresAtMs: BigInt(session.expiresAt.toMillis()),
  };
}
// The stored key is unique to the product, so one installation that serves
// two products holds a separate device in each.
function deviceInfo(bankId: string, device?: Device) {
  if (!device || !z.uuidv4().safeParse(device.key).success)
    invalid("Expected a random device UUID");
  const parsed = deviceInfoSchema.safeParse({
    name: device.name,
    platform: device.platform,
    kind: Object.keys(kinds).find(
      (key) => kinds[key as keyof typeof kinds] === device.kind,
    ),
  });
  if (!parsed.success) invalid("Invalid device details");
  return { key: hashParts(bankId, device.key), info: parsed.data };
}
function stale(): never {
  throw new ConnectError("Open the session again", Code.FailedPrecondition);
}
export function createSessionsService(
  runtime: Runtime,
): ServiceImpl<typeof SessionsService> {
  async function exchange(
    context: HandlerContext,
    bankId: string,
    device: Device | undefined,
    challenge?: string,
  ) {
    const { uid, authenticatedAt } = await freshIdentity(runtime, context);
    if (!isBankId(bankId)) invalid("Unknown product");
    const { key, info } = deviceInfo(bankId, device);
    const now = runtime.clock();
    // Bind each choice to the incoming device and the exact sessions shown.
    function sign(
      sessions: AccountSession[],
      slot: AccountSession,
      until: number,
    ) {
      return (
        until +
        "." +
        mac(
          runtime.secret,
          "replace",
          uid,
          bankId,
          key,
          until,
          slot.id,
          sessions.map((item) => item.id),
        )
      );
    }
    const token = randomBytes(32).toString("base64url");
    const request = {
      uid,
      bankId,
      deviceKey: key,
      device: info,
      expiresAt: now + duration,
      credential: { hash: sha256Hex(token), authenticatedAt },
    };
    let result: OpenAccountSessionResult;
    if (challenge === undefined) {
      result = await runtime.sessions.open(request);
    } else {
      const until = Number(challenge.split(".")[0]);
      if (!isUnixMillis(until) || until <= now) stale();
      const sessions = await runtime.sessions.activeSessions(uid, bankId);
      const chosen = sessions.find((slot) =>
        constantTimeEquals(sign(sessions, slot, until), challenge),
      );
      if (!chosen) stale();
      result = await runtime.sessions.replace({
        ...request,
        sessionId: chosen.id,
        expectedSessionIds: sessions.map((item) => item.id),
      });
    }
    if (result.status === "reauthenticate") unauthenticated();
    if (result.status === "stale") stale();
    if (result.status === "limit") {
      const sessions = result.candidates.map((candidate) => candidate.session);
      const choices = result.candidates.map((candidate) => ({
        label: candidate.name,
        lastActiveAtMs: BigInt(candidate.lastActive),
        challenge: sign(sessions, candidate.session, now + 120000),
      }));
      return { case: "limit" as const, value: { choices } };
    }
    const session = result.session;
    setSessionCookie(
      context,
      [Buffer.from(uid).toString("base64url"), bankId, token].join("."),
      Math.floor((session.expiresAt.toMillis() - now) / 1000),
    );
    return { case: "session" as const, value: describe(uid, bankId, session) };
  }

  return {
    async open(request, context) {
      return {
        result: await exchange(context, request.bankId, request.device),
      };
    },
    async replace(request, context) {
      const result = await exchange(
        context,
        request.bankId,
        request.device,
        request.challenge,
      );
      if (result.case !== "session") stale();
      return { session: result.value };
    },
    current(_, context) {
      const { uid, bankId, session } = current(context);
      return { session: describe(uid, bankId, session) };
    },
    async list(_, context) {
      const { uid, bankId, session, slots } = current(context);
      const devices = (await runtime.sessions.list(uid, bankId)).map(
        (device) => {
          const slot = slots.find((item) => item.deviceKey === device.key);
          return {
            name: device.name,
            platform: device.platform,
            kind: kinds[device.kind],
            status: states[device.session],
            firstSeenAtMs: BigInt(device.firstSeen),
            lastActiveAtMs: BigInt(device.lastActive),
            current: slot?.id === session.id,
            handle: slot ? handle(slot) : "",
          };
        },
      );
      return { devices, limit: accountSessionLimit };
    },
    async revoke(request, context) {
      const { uid, bankId, session, slots } = current(context);
      const target = slots.find((item) => handle(item) === request.handle);
      if (!target) throw new ConnectError("Unknown session", Code.NotFound);
      const own = target.id === session.id;
      await runtime.sessions.end(
        uid,
        bankId,
        target.id,
        own ? "closed" : "revoked",
      );
      if (own) clearSessionCookie(context);
      return {};
    },
    async recordActivity(_, context) {
      const { uid, bankId, session } = current(context);
      const status = await runtime.sessions.recordActivity(
        uid,
        bankId,
        session.id,
      );
      if (status === "inactive") unauthenticated();
      return { updated: status === "updated" };
    },
  };
}
