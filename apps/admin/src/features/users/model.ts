export type Device = {
  key: string;
  name: string;
  kind: "laptop" | "phone" | "tablet" | "desktop";
  platform: string;
  firstSeen: number;
  lastActive: number;
  session: "active" | "closed" | "revoked" | "expired";
};

export type Account = {
  uid: string;
  name: string;
  email: string | null;
  method: "Google" | "Correo" | "Invitado";
  created: number;
  devices: Device[];
};

export const sessionLabels = {
  active: "Activa",
  closed: "Cerrada",
  revoked: "Revocada",
  expired: "Caducada",
};
export const sessionLimit = 2;

export function recentlyActive(device: Device, now: number) {
  return device.session === "active" && now - device.lastActive < 10 * 60_000;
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

export function relativeTime(time: number, now: number) {
  const minutes = Math.floor((now - time) / 60_000);
  if (minutes < 1) return "Ahora";
  if (minutes < 60) return `Hace ${minutes} min`;
  if (minutes < 1440) return `Hace ${Math.floor(minutes / 60)} h`;
  const days = Math.floor(minutes / 1440);
  return days === 1 ? "Hace 1 día" : `Hace ${days} días`;
}

export function formatDate(time: number, withTime = false) {
  return new Intl.DateTimeFormat("es-ES", {
    timeZone: "UTC",
    day: "numeric",
    month: "short",
    year: "numeric",
    ...(withTime && { hour: "2-digit", minute: "2-digit" }),
  }).format(time);
}
