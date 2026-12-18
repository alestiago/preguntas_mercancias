import type { DeviceInfo } from "@repasar/firebase-client";

export { accountSessionLimit } from "@repasar/firebase-client/limits";
export type { AccountKind } from "./accounts.ts";

// Safe for the admin UI. Session identifiers stay on the server.
export type AccountDevice = DeviceInfo & {
  key: string;
  /** The product whose sessions the device counts against. */
  bankId: string;
  firstSeen: number;
  lastActive: number;
  session: "active" | "closed" | "revoked" | "expired";
};
