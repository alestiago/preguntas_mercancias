import { randomBytes } from "node:crypto";
import {
  Code,
  ConnectError,
  type HandlerContext,
  type ServiceImpl,
} from "@connectrpc/connect";
import { deviceInfoSchema, type Session } from "@repasar/firebase-client";
import { sessionLimit } from "@repasar/user_repositories";
import { z } from "zod";
import type { SessionsService } from "../../../gen/repasar/api/services/sessions/v1/service_pb.js";
import {
  type Device,
  DeviceKind,
  SessionStatus,
} from "../../../gen/repasar/api/services/sessions/v1/types_pb.js";
import {
  cookieFlags,
  cookieName,
  current,
  freshIdentity,
  hash,
  invalid,
  mac,
  matches,
  unauthenticated,
} from "../../platform/auth.js";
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
const duration = 30 * 24 * 60 * 60 * 1000;
const handle = (session: Session) => hash(session.id);
function describe(uid: string, session: Session) {
  return {
    uid,
    handle: handle(session),
    expiresAtMs: BigInt(session.expiresAt.toMillis()),
  };
}
function deviceInfo(device?: Device) {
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
  return { key: hash(device.key), info: parsed.data };
}
function stale(): never {
  throw new ConnectError("Open the session again", Code.FailedPrecondition);
}
function clear(context: HandlerContext) {
  context.responseHeader.set(
    "set-cookie",
    cookieName + "=; " + cookieFlags + "; Max-Age=0",
  );
}
export function createSessionsService(
  runtime: Runtime,
): ServiceImpl<typeof SessionsService> {
  async function exchange(
    context: HandlerContext,
    device: Device | undefined,
    challenge?: string,
  ) {
    const { uid, authenticatedAt } = await freshIdentity(runtime, context);
    const { key, info } = deviceInfo(device);
    const now = runtime.clock();
    // Bind each choice to the incoming device and the exact slot generations shown.
    function sign(slots: Session[], slot: Session, until: number) {
      return (
        until +
        "." +
        mac(
          runtime,
          "replace",
          uid,
          key,
          until,
          slot.id,
          slots.map((item) => item.id),
        )
      );
    }
    let replace: string | undefined;
    let expectedSlots: string[] | undefined;
    if (challenge !== undefined) {
      const until = Number(challenge.split(".")[0]);
      if (!Number.isSafeInteger(until) || until <= now) stale();
      const slots = (
        await runtime.firebase.sessionDevices.reader.sessions(uid)
      ).filter((slot) => slot.expiresAt.toMillis() > now);
      replace = slots.find((slot) =>
        matches(sign(slots, slot, until), challenge),
      )?.id;
      if (!replace) stale();
      expectedSlots = slots.map((item) => item.id);
    }
    const token = randomBytes(32).toString("base64url");
    const result = await runtime.sessions.open(
      uid,
      key,
      info,
      now + duration,
      replace,
      { credentialHash: hash(token), authenticatedAt, expectedSlots },
    );
    if (result.status === "reauthenticate") unauthenticated();
    if (result.status === "stale") stale();
    if (result.status === "limit") {
      const choices = await Promise.all(
        result.sessions.map(async (slot) => {
          const stored = await runtime.firebase.sessionDevices.reader.get(
            uid,
            slot.deviceKey,
          );
          if (!stored) stale();
          return {
            label: stored.name,
            lastActiveAtMs: BigInt(stored.lastActiveAt.toMillis()),
            challenge: sign(result.sessions, slot, now + 120000),
          };
        }),
      );
      return { case: "limit" as const, value: { choices } };
    }
    const session = result.session;
    const value = Buffer.from(uid).toString("base64url") + "." + token;
    context.responseHeader.set(
      "set-cookie",
      cookieName +
        "=" +
        value +
        "; " +
        cookieFlags +
        "; Max-Age=" +
        Math.floor((session.expiresAt.toMillis() - now) / 1000),
    );
    return { case: "session" as const, value: describe(uid, session) };
  }

  return {
    async open(request, context) {
      return { result: await exchange(context, request.device) };
    },
    async replace(request, context) {
      const result = await exchange(context, request.device, request.challenge);
      if (result.case !== "session") stale();
      return { session: result.value };
    },
    current(_, context) {
      const { uid, session } = current(context);
      return { session: describe(uid, session) };
    },
    async list(_, context) {
      const { uid, session, slots } = current(context);
      const devices = (await runtime.sessions.list(uid)).map((device) => {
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
      });
      return { devices, limit: sessionLimit };
    },
    async revoke(request, context) {
      const { uid, session, slots } = current(context);
      const target = slots.find((item) => handle(item) === request.handle);
      if (!target) throw new ConnectError("Unknown session", Code.NotFound);
      const own = target.id === session.id;
      await runtime.sessions.end(uid, target.id, own ? "closed" : "revoked");
      if (own) clear(context);
      return {};
    },
    async recordActivity(_, context) {
      const { uid, session } = current(context);
      const status = await runtime.sessions.recordActivity(uid, session.id);
      if (status === "inactive") unauthenticated();
      return { updated: status === "updated" };
    },
  };
}
