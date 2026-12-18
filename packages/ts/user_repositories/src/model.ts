import type { DeviceInfo } from "@repasar/firebase-client";

export { sessionLimit } from "@repasar/firebase-client/limits";

// Safe for the admin UI. Session identifiers stay on the server.
export type SessionDevice = DeviceInfo & {
  key: string;
  firstSeen: number;
  lastActive: number;
  session: "active" | "closed" | "revoked" | "expired";
};
