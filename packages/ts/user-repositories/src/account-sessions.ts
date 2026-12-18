import { randomUUID } from "node:crypto";
import {
  Timestamp,
  accountSessionLimit,
  deviceInfoSchema,
  type AccountSession,
  type DeviceInfo,
  type StoreReaders,
  type Stores,
} from "@repasar/firebase-client";
import type { AccountDevice } from "./model.ts";

/** Binds a session to a hashed cookie secret and the Firebase sign-in time. */
export type SessionCredential = { hash: string; authenticatedAt: number };

export type OpenRequest = {
  uid: string;
  /** The product whose slots the session takes (ADR 0014). */
  bankId: string;
  /** Unique to the product: a device key never moves between products. */
  deviceKey: string;
  device: DeviceInfo;
  /** Server-controlled expiry in Unix milliseconds. */
  expiresAt: number;
  /** Omitted only by local sample tools. Such sessions cannot authorize API requests. */
  credential?: SessionCredential;
};

export type ReplaceRequest = OpenRequest & {
  /** The session the user chose to end. */
  sessionId: string;
  /** The sessions the choice was offered against. Any change makes it stale. */
  expectedSessionIds?: string[];
};

/** An active session the user may choose to replace at the limit. */
export type ReplacementCandidate = {
  session: AccountSession;
  name: string;
  lastActive: number;
};

export type OpenResult =
  | { status: "opened" | "reused"; session: AccountSession }
  | { status: "limit"; candidates: ReplacementCandidate[] }
  | { status: "stale" }
  | { status: "reauthenticate" };

const activityInterval = 5 * 60_000;

function current(sessions: AccountSession[], now: number) {
  return sessions.filter((session) => session.expiresAt.toMillis() > now);
}

// An ending never predates the sign-in it ends.
function endedAt(session: AccountSession, now: number) {
  return Timestamp.fromMillis(
    Math.max(now, session.authenticatedAt?.toMillis() ?? 0),
  );
}

async function candidates(
  reader: StoreReaders,
  uid: string,
  sessions: AccountSession[],
): Promise<ReplacementCandidate[]> {
  return Promise.all(
    sessions.map(async (session) => {
      const device = await reader.accountSessions.device(
        uid,
        session.deviceKey,
      );
      if (!device) throw new Error("Missing device for an active session");
      return {
        session,
        name: device.name,
        lastActive: device.lastActiveAt.toMillis(),
      };
    }),
  );
}

/** Call with the authenticated UID and a server-controlled expiry. No client credentials are persisted. */
export class AccountSessionsRepository {
  private readonly stores: Stores;
  private readonly clock: () => number;
  constructor(stores: Stores, clock: () => number = Date.now) {
    this.stores = stores;
    this.clock = clock;
  }

  /** One product's unexpired sessions, including their identifiers. Keep them on the server. */
  async activeSessions(uid: string, bankId: string): Promise<AccountSession[]> {
    return current(
      await this.stores.reader.accountSessions.sessions(uid, bankId),
      this.clock(),
    );
  }

  /**
   * One product's devices, or every product's without `bankId`, by last
   * activity and read at one snapshot. Session identifiers are omitted.
   */
  list(uid: string, bankId?: string): Promise<AccountDevice[]> {
    return this.stores.read(async (reader) => {
      const devices = (await reader.accountSessions.devices(uid)).filter(
        (device) => bankId === undefined || device.bankId === bankId,
      );
      const banks = [...new Set(devices.map((device) => device.bankId))];
      const slots = await Promise.all(
        banks.map((bank) => reader.accountSessions.sessions(uid, bank)),
      );
      const active = new Set(
        current(slots.flat(), this.clock()).map((session) => session.deviceKey),
      );
      return devices
        .map<AccountDevice>((device) => ({
          key: device.key,
          bankId: device.bankId,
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

  /** Reuse this device's session or start one. At the limit, offer the candidates for `replace`. */
  open(request: OpenRequest): Promise<OpenResult> {
    return this.admit(request);
  }

  /** Start a session in place of a chosen one. A stale choice cannot end a newer session. */
  replace(request: ReplaceRequest): Promise<OpenResult> {
    return this.admit(request, request);
  }

  // Serialize admission on one account document, including the first sign-in.
  private admit(
    request: OpenRequest,
    replacement?: Pick<ReplaceRequest, "sessionId" | "expectedSessionIds">,
  ): Promise<OpenResult> {
    const { uid, bankId, deviceKey: key, credential, expiresAt } = request;
    const metadata = deviceInfoSchema.parse(request.device);
    return this.stores.runTransaction(async (reader, writer) => {
      const now = this.clock();
      const sessions = current(
        await reader.accountSessions.sessions(uid, bankId),
        now,
      );
      const existing = sessions.find((session) => session.deviceKey === key);
      const expected = replacement?.expectedSessionIds;
      if (
        expected &&
        (expected.length !== sessions.length ||
          sessions.some((slot) => !expected.includes(slot.id)) ||
          existing)
      )
        return { status: "stale" };
      const binding = credential
        ? {
            credentialHash: credential.hash,
            authenticatedAt: Timestamp.fromMillis(credential.authenticatedAt),
          }
        : {};
      if (existing) {
        if (!credential) return { status: "reused", session: existing };
        if (
          existing.authenticatedAt &&
          existing.authenticatedAt.toMillis() > credential.authenticatedAt
        )
          return { status: "reauthenticate" };
        const refreshed = { ...existing, ...binding };
        writer.accountSessions.setSessions(
          uid,
          bankId,
          sessions.map((item) => (item === existing ? refreshed : item)),
        );
        return { status: "reused", session: refreshed };
      }
      if (!Number.isSafeInteger(expiresAt) || expiresAt <= now)
        throw new RangeError("Expected a future expiry");

      const previous = await reader.accountSessions.device(uid, key);
      if (previous && previous.bankId !== bankId)
        throw new Error("The device belongs to another product");
      // A token refresh keeps the previous Firebase sign-in time.
      if (
        credential &&
        previous?.endedAt &&
        credential.authenticatedAt <= previous.endedAt.toMillis()
      )
        return { status: "reauthenticate" };
      const replaced = replacement
        ? sessions.find((session) => session.id === replacement.sessionId)
        : undefined;
      if (replacement && !replaced) return { status: "stale" };
      if (!replaced && sessions.length >= accountSessionLimit)
        return {
          status: "limit",
          candidates: await candidates(reader, uid, sessions),
        };

      if (replaced) {
        const old = await reader.accountSessions.device(
          uid,
          replaced.deviceKey,
        );
        if (!old) throw new Error("Missing device for an active session");
        writer.accountSessions.setDevice(uid, replaced.deviceKey, {
          ...old,
          endedBy: "revoked",
          endedAt: endedAt(replaced, now),
        });
      }
      const session = {
        deviceKey: key,
        id: randomUUID(),
        ...binding,
        expiresAt: Timestamp.fromMillis(expiresAt),
      };
      const timestamp = Timestamp.fromMillis(now);
      writer.accountSessions.setDevice(uid, key, {
        ...metadata,
        bankId,
        firstSeenAt: previous?.firstSeenAt ?? timestamp,
        lastActiveAt: timestamp,
        endedBy: null,
      });
      writer.accountSessions.setSessions(uid, bankId, [
        ...sessions.filter((item) => item !== replaced),
        session,
      ]);
      return { status: "opened", session };
    });
  }

  /** Report meaningful activity. Writes at most once every five minutes. */
  recordActivity(uid: string, bankId: string, sessionId: string) {
    return this.update(uid, bankId, sessionId, "activity");
  }

  /** Free the slot: `closed` by its own device, `revoked` from another. */
  end(
    uid: string,
    bankId: string,
    sessionId: string,
    reason: "closed" | "revoked",
  ) {
    return this.update(uid, bankId, sessionId, reason);
  }

  private update(
    uid: string,
    bankId: string,
    sessionId: string,
    action: "activity" | "closed" | "revoked",
  ) {
    return this.stores.runTransaction(async (reader, writer) => {
      const now = this.clock();
      const sessions = current(
        await reader.accountSessions.sessions(uid, bankId),
        now,
      );
      const session = sessions.find((item) => item.id === sessionId);
      if (!session) return "inactive" as const;
      const device = await reader.accountSessions.device(
        uid,
        session.deviceKey,
      );
      if (!device) throw new Error("Missing device for an active session");
      if (action === "activity") {
        if (now - device.lastActiveAt.toMillis() < activityInterval)
          return "throttled" as const;
        writer.accountSessions.setDevice(uid, session.deviceKey, {
          ...device,
          lastActiveAt: Timestamp.fromMillis(now),
        });
      } else {
        writer.accountSessions.setDevice(uid, session.deviceKey, {
          ...device,
          endedBy: action,
          endedAt: endedAt(session, now),
        });
        writer.accountSessions.setSessions(
          uid,
          bankId,
          sessions.filter((item) => item.id !== sessionId),
        );
      }
      return "updated" as const;
    });
  }
}
