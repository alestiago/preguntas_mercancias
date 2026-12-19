import { randomUUID } from "node:crypto";
import {
  Timestamp,
  accountSessionLimit,
  deviceInfoSchema,
  type AccountSession,
  type DeviceInfo,
  type StoreReaders,
  type StoreWriters,
} from "@repasar/firebase-client";
import { isUnixMillis, minute, unique } from "@repasar/ts-kit";
import type { AccountDevice } from "../model.ts";
import { StoreRepository } from "../store-repository.ts";

/** Binds an account session to a hashed cookie secret and the Firebase sign-in time. */
export type AccountSessionCredential = { hash: string; authenticatedAt: number };

export type OpenAccountSessionRequest = {
  uid: string;
  /** The product whose slots the session takes (ADR 0014). */
  bankId: string;
  /** Unique to the product: a device key never moves between products. */
  deviceKey: string;
  device: DeviceInfo;
  /** Server-controlled expiry in Unix milliseconds. */
  expiresAt: number;
  /** Omitted only by local sample tools. Such sessions cannot authorize API requests. */
  credential?: AccountSessionCredential;
};

export type ReplaceAccountSessionRequest = OpenAccountSessionRequest & {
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

export type OpenAccountSessionResult =
  | { status: "opened" | "reused"; session: AccountSession }
  | { status: "limit"; candidates: ReplacementCandidate[] }
  | { status: "stale" }
  | { status: "reauthenticate" };

const activityInterval = 5 * minute;

function unexpired(sessions: AccountSession[], now: number) {
  return sessions.filter((session) => session.expiresAt.toMillis() > now);
}

// An ending never predates the sign-in it ends.
function endedAt(session: AccountSession, now: number) {
  return Timestamp.fromMillis(
    Math.max(now, session.authenticatedAt?.toMillis() ?? 0),
  );
}

function credentialFields(credential: AccountSessionCredential | undefined) {
  return credential
    ? {
        credentialHash: credential.hash,
        authenticatedAt: Timestamp.fromMillis(credential.authenticatedAt),
      }
    : {};
}

/**
 * Whether a replacement was chosen among other sessions than the current
 * ones, or for a device that has meanwhile taken a slot.
 */
function isStale(
  sessions: AccountSession[],
  expectedSessionIds: string[] | undefined,
  deviceHasSession: boolean,
) {
  return (
    expectedSessionIds !== undefined &&
    (deviceHasSession ||
      expectedSessionIds.length !== sessions.length ||
      sessions.some((session) => !expectedSessionIds.includes(session.id)))
  );
}

async function activeDevice(reader: StoreReaders, uid: string, key: string) {
  const device = await reader.accountSessions.device(uid, key);
  if (!device) throw new Error("Missing device for an active session");
  return device;
}

/** One product's unexpired sessions, and the one with `sessionId` and its device. */
async function findActive(
  reader: StoreReaders,
  uid: string,
  bankId: string,
  sessionId: string,
  now: number,
) {
  const sessions = unexpired(
    await reader.accountSessions.sessions(uid, bankId),
    now,
  );
  const session = sessions.find((item) => item.id === sessionId);
  if (!session) return null;
  const device = await activeDevice(reader, uid, session.deviceKey);
  return { sessions, session, device };
}

async function candidates(
  reader: StoreReaders,
  uid: string,
  sessions: AccountSession[],
): Promise<ReplacementCandidate[]> {
  return Promise.all(
    sessions.map(async (session) => {
      const device = await activeDevice(reader, uid, session.deviceKey);
      return {
        session,
        name: device.name,
        lastActive: device.lastActiveAt.toMillis(),
      };
    }),
  );
}

// The device already holds a slot: keep it, bound to the newer sign-in.
function reuse(
  writer: StoreWriters,
  { uid, bankId, credential }: OpenAccountSessionRequest,
  sessions: AccountSession[],
  existing: AccountSession,
): OpenAccountSessionResult {
  if (!credential) return { status: "reused", session: existing };
  if (
    existing.authenticatedAt &&
    existing.authenticatedAt.toMillis() > credential.authenticatedAt
  )
    return { status: "reauthenticate" };
  const refreshed = { ...existing, ...credentialFields(credential) };
  writer.accountSessions.setSessions(
    uid,
    bankId,
    sessions.map((item) => (item === existing ? refreshed : item)),
  );
  return { status: "reused", session: refreshed };
}

/** Call with the authenticated UID and a server-controlled expiry. No client credentials are persisted. */
export class AccountSessionsRepository extends StoreRepository {
  /** One product's unexpired sessions, including their identifiers. Keep them on the server. */
  async activeSessions(uid: string, bankId: string): Promise<AccountSession[]> {
    return unexpired(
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
      const slots = await Promise.all(
        unique(devices.map((device) => device.bankId)).map((bank) =>
          reader.accountSessions.sessions(uid, bank),
        ),
      );
      const active = new Set(
        unexpired(slots.flat(), this.clock()).map(
          (session) => session.deviceKey,
        ),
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
  open(request: OpenAccountSessionRequest): Promise<OpenAccountSessionResult> {
    return this.admit(request);
  }

  /** Start a session in place of a chosen one. A stale choice cannot end a newer session. */
  replace(
    request: ReplaceAccountSessionRequest,
  ): Promise<OpenAccountSessionResult> {
    return this.admit(request, request);
  }

  // Serialize admission on one account document, including the first sign-in.
  private admit(
    request: OpenAccountSessionRequest,
    replacement?: Pick<
      ReplaceAccountSessionRequest,
      "sessionId" | "expectedSessionIds"
    >,
  ): Promise<OpenAccountSessionResult> {
    const { uid, bankId, deviceKey: key, credential, expiresAt } = request;
    const metadata = deviceInfoSchema.parse(request.device);
    return this.stores.runTransaction(async (reader, writer) => {
      const now = this.clock();
      const sessions = unexpired(
        await reader.accountSessions.sessions(uid, bankId),
        now,
      );
      const existing = sessions.find((session) => session.deviceKey === key);
      if (
        isStale(sessions, replacement?.expectedSessionIds, existing !== undefined)
      )
        return { status: "stale" };
      if (existing) return reuse(writer, request, sessions, existing);
      if (!isUnixMillis(expiresAt) || expiresAt <= now)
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
        const old = await activeDevice(reader, uid, replaced.deviceKey);
        writer.accountSessions.setDevice(uid, replaced.deviceKey, {
          ...old,
          endedBy: "revoked",
          endedAt: endedAt(replaced, now),
        });
      }
      const session = {
        deviceKey: key,
        id: randomUUID(),
        ...credentialFields(credential),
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
  recordActivity(
    uid: string,
    bankId: string,
    sessionId: string,
  ): Promise<"updated" | "throttled" | "inactive"> {
    return this.stores.runTransaction(async (reader, writer) => {
      const now = this.clock();
      const found = await findActive(reader, uid, bankId, sessionId, now);
      if (!found) return "inactive";
      const { session, device } = found;
      if (now - device.lastActiveAt.toMillis() < activityInterval)
        return "throttled";
      writer.accountSessions.setDevice(uid, session.deviceKey, {
        ...device,
        lastActiveAt: Timestamp.fromMillis(now),
      });
      return "updated";
    });
  }

  /** Free the slot: `closed` by its own device, `revoked` from another. */
  end(
    uid: string,
    bankId: string,
    sessionId: string,
    reason: "closed" | "revoked",
  ): Promise<"ended" | "inactive"> {
    return this.stores.runTransaction(async (reader, writer) => {
      const now = this.clock();
      const found = await findActive(reader, uid, bankId, sessionId, now);
      if (!found) return "inactive";
      const { sessions, session, device } = found;
      writer.accountSessions.setDevice(uid, session.deviceKey, {
        ...device,
        endedBy: reason,
        endedAt: endedAt(session, now),
      });
      writer.accountSessions.setSessions(
        uid,
        bankId,
        sessions.filter((item) => item !== session),
      );
      return "ended";
    });
  }
}
