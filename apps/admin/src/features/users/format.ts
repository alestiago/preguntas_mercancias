import { day, hour, minute } from "@repasar/ts-kit";
import type { AccountKind, Device } from "./model";

export const accountKindLabels: Record<AccountKind, string> = {
  google: "Google",
  email: "Correo",
  guest: "Invitado",
};

export const sessionLabels: Record<Device["session"], string> = {
  active: "Activa",
  closed: "Cerrada",
  revoked: "Revocada",
  expired: "Caducada",
};

// Bank IDs come from the API catalog. Unknown ones show as stored.
const productLabels: Record<string, string> = {
  mercancias: "Mercancías",
  scs_enfermero: "Enfermería SCS",
  scs_celador: "Celador SCS",
};

export function productLabel(bankId: string) {
  return productLabels[bankId] ?? bankId;
}

export function relativeTime(time: number, now: number) {
  const elapsed = now - time;
  if (elapsed < minute) return "Ahora";
  if (elapsed < hour) return `Hace ${Math.floor(elapsed / minute)} min`;
  if (elapsed < day) return `Hace ${Math.floor(elapsed / hour)} h`;
  const days = Math.floor(elapsed / day);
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
