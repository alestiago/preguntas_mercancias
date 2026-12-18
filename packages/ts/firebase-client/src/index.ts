import { getApps, initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";
import { billingStores } from "./billing.ts";
import { purchaseStores } from "./purchases.ts";
import { sessionDeviceStores } from "./session-devices.ts";

export { Timestamp } from "firebase-admin/firestore";
export * from "./schemas.ts";
export * from "./purchases.ts";
export * from "./orders.ts";
export * from "./recovery-codes.ts";
export * from "./billing.ts";
export * from "./session-devices.ts";

export function firebaseClient(projectId: string) {
  const name = "repasar-" + projectId;
  const app =
    getApps().find((app) => app.name === name) ??
    initializeApp({ projectId }, name);
  const db = getFirestore(app);
  return {
    auth: getAuth(app),
    sessionDevices: sessionDeviceStores(db),
    purchases: purchaseStores(db),
    billing: billingStores(db),
  };
}

// Keep local tests and sample data tools isolated from deployed projects.
export function emulatorClient() {
  if (
    process.env.FIRESTORE_EMULATOR_HOST !== "127.0.0.1:8180" ||
    process.env.FIREBASE_AUTH_EMULATOR_HOST !== "127.0.0.1:9099"
  ) {
    throw new Error("Expected local Repasar Firestore and Auth emulators.");
  }
  return firebaseClient("demo-repasar");
}
