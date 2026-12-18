import { randomUUID } from "node:crypto";
import {
  Timestamp,
  deviceInfoSchema,
  type DeviceInfo,
  type Session,
  type SessionDeviceStores,
} from "@repasar/firebase-client";
import { sessionLimit, type SessionDevice } from "./model.ts";

export type OpenResult =
  | { status: "opened" | "reused"; session: Session }
  | { status: "limit"; sessions: Session[] }
  | { status: "stale" }
  | { status: "reauthenticate" };

const activityInterval = 5 * 60_000;
function current(sessions: Session[], now: number) {
  return sessions.filter((session) => session.expiresAt.toMillis() > now);
}

/** Call with the authenticated UID and a server-controlled expiry. No client credentials are persisted. */
export class SessionDevicesRepository {
  private stores: SessionDeviceStores;
  private clock: () => number;
  constructor(stores: SessionDeviceStores, clock: () => number = Date.now) {
    this.stores = stores;
    this.clock = clock;
  }

  list(uid: string): Promise<SessionDevice[]> {
    return this.stores.read(async (reader) => {
      const [slots, devices] = await Promise.all([
        reader.sessions(uid),
        reader.list(uid),
      ]);
      const active = new Set(
        current(slots, this.clock()).map((session) => session.deviceKey),
      );
      return devices
        .map<SessionDevice>((device) => ({
          key: device.key,
          name: device.name,
          kind: device.kind,
          platform: device.platform,
          firstSeen: device.firstSeenAt.toMillis(),
          lastActive: device.lastActiveAt.toMillis(),
          session: active.has(device.key)
            ? "active"
            : (device.endedBy ?? "expired"),
        }))
        .sort((a, b) => b.lastActive - a.lastActive);
    });
  }

  /** Serialize admission on one account document, including the first sign-in. */
  open(
    uid: string,
    key: string,
    info: DeviceInfo,
    expiresAt: number,
    replaceSessionId?: string,
    exchange?: {
      credentialHash: string;
      authenticatedAt: number;
      expectedSlots?: string[];
    },
  ): Promise<OpenResult> {
    const metadata = deviceInfoSchema.parse(info);
    return this.stores.runTransaction(async (reader, writer) => {
      const slots = await reader.sessions(uid);
      const now = this.clock();
      const sessions = current(slots, now);
      const existing = sessions.find((session) => session.deviceKey === key);
      const expected = exchange?.expectedSlots;
      if (
        expected &&
        (expected.length !== sessions.length ||
          sessions.some((slot) => !expected.includes(slot.id)) ||
          existing)
      )
        return { status: "stale" };
      const credential = exchange
        ? {
            credentialHash: exchange.credentialHash,
            authenticatedAt: Timestamp.fromMillis(exchange.authenticatedAt),
          }
        : {};
      if (existing) {
        if (!exchange) return { status: "reused", session: existing };
        if (
          existing.authenticatedAt &&
          existing.authenticatedAt.toMillis() > exchange.authenticatedAt
        )
          return { status: "reauthenticate" };
        const refreshed = { ...existing, ...credential };
        writer.setSessions(
          uid,
          sessions.map((item) => (item === existing ? refreshed : item)),
        );
        return { status: "reused", session: refreshed };
      }
      if (!Number.isSafeInteger(expiresAt) || expiresAt <= now)
        throw new RangeError("Expected a future expiry");

      const previous = await reader.get(uid, key);
      // A token refresh keeps the previous Firebase sign-in time.
      if (
        exchange &&
        previous?.endedAt &&
        exchange.authenticatedAt <= previous.endedAt.toMillis()
      )
        return { status: "reauthenticate" };
      const replace = sessions.find(
        (session) => session.id === replaceSessionId,
      );
      if (replaceSessionId !== undefined && !replace)
        return { status: "stale" };
      if (!replace && sessions.length >= sessionLimit)
        return { status: "limit", sessions };

      if (replace) {
        const old = await reader.get(uid, replace.deviceKey);
        if (!old) throw new Error("Missing device for an active session");
        writer.set(uid, replace.deviceKey, {
          ...old,
          endedBy: "revoked",
          endedAt: Timestamp.fromMillis(
            Math.max(now, replace.authenticatedAt?.toMillis() ?? 0),
          ),
        });
      }
      const session = {
        deviceKey: key,
        id: randomUUID(),
        ...credential,
        expiresAt: Timestamp.fromMillis(expiresAt),
      };
      const timestamp = Timestamp.fromMillis(now);
      writer.set(uid, key, {
        ...metadata,
        firstSeenAt: previous?.firstSeenAt ?? timestamp,
        lastActiveAt: timestamp,
        endedBy: null,
      });
      writer.setSessions(uid, [
        ...sessions.filter((item) => item !== replace),
        session,
      ]);
      return { status: "opened", session };
    });
  }

  recordActivity(uid: string, sessionId: string) {
    return this.update(uid, sessionId, "activity");
  }

  end(uid: string, sessionId: string, reason: "closed" | "revoked") {
    return this.update(uid, sessionId, reason);
  }

  private update(
    uid: string,
    sessionId: string,
    action: "activity" | "closed" | "revoked",
  ) {
    return this.stores.runTransaction(async (reader, writer) => {
      const slots = await reader.sessions(uid);
      const now = this.clock();
      const sessions = current(slots, now);
      const session = sessions.find((item) => item.id === sessionId);
      if (!session) return "inactive" as const;
      const device = await reader.get(uid, session.deviceKey);
      if (!device) throw new Error("Missing device for an active session");
      if (action === "activity") {
        if (now - device.lastActiveAt.toMillis() < activityInterval)
          return "throttled" as const;
        writer.set(uid, session.deviceKey, {
          ...device,
          lastActiveAt: Timestamp.fromMillis(now),
        });
      } else {
        writer.set(uid, session.deviceKey, {
          ...device,
          endedBy: action,
          endedAt: Timestamp.fromMillis(
            Math.max(now, session.authenticatedAt?.toMillis() ?? 0),
          ),
        });
        writer.setSessions(
          uid,
          sessions.filter((item) => item.id !== sessionId),
        );
      }
      return "updated" as const;
    });
  }
}
