import { minute } from "@repasar/ts-kit";
import type {
  AccountDevice,
  AccountKind,
} from "@repasar/user-repositories/model";
export { accountSessionLimit as sessionLimit } from "@repasar/user-repositories/model";
export type { AccountKind };

export type Device = AccountDevice;

export type Account = {
  uid: string;
  name: string;
  email: string | null;
  kind: AccountKind;
  created: number;
  devices: Device[];
};

export function recentlyActive(device: Device, now: number) {
  return device.session === "active" && now - device.lastActive < 10 * minute;
}

export function matches(account: Account, search: string) {
  return [account.name, account.email, account.uid].some(
    (value) => value && normalize(value).includes(normalize(search.trim())),
  );
}

export function normalize(value: string) {
  return value.toLowerCase().normalize("NFD").replace(/\p{M}/gu, "");
}

export function mostRecentFirst(a: Device, b: Device) {
  return b.lastActive - a.lastActive;
}
