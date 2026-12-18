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
