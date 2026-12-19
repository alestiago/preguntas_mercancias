import type { DeviceInfo } from "@repasar/firebase-client";
import type { AccountKind } from "./accounts/account-kind.ts";

export { accountSessionLimit } from "@repasar/firebase-client/limits";
export type { AccountKind };

// Safe for the admin UI. Session identifiers stay on the server.
export type AccountDevice = DeviceInfo & {
  key: string;
  /** The product whose sessions the device counts against. */
  bankId: string;
  firstSeen: number;
  lastActive: number;
  session: "active" | "closed" | "revoked" | "expired";
};

/** One account as the admin portal lists it: its Firebase user and every product's devices. */
export type AccountOverview = {
  uid: string;
  displayName: string | null;
  email: string | null;
  kind: AccountKind;
  /** Unix milliseconds. */
  created: number;
  devices: AccountDevice[];
};
