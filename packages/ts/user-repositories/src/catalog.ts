// Every product served by this backend, keyed by the bank ID its app sends
// (`QuestionBank.id`). Purchases, orders and session slots store the ID, so
// never rename one after a release (ADR 0014).
export const catalog = {
  mercancias: { name: "Repasar Mercancías" },
  scs_enfermero: { name: "Repasar Enfermería SCS" },
  scs_celador: { name: "Repasar Celador SCS" },
} as const satisfies Record<string, { name: string }>;

export type BankId = keyof typeof catalog;

export const bankIds = Object.keys(catalog) as BankId[];

export function isBankId(value: string): value is BankId {
  return Object.hasOwn(catalog, value);
}
