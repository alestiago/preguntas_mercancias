import { getApps, initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";
import { sessionDeviceStores } from "./session-devices.ts";

export { Timestamp } from "firebase-admin/firestore";
export * from "./schemas.ts";
export * from "./session-devices.ts";

export function firebaseClient(projectId: string) {
  const name = "repasar-" + projectId;
  const app =
    getApps().find((app) => app.name === name) ??
    initializeApp({ projectId }, name);
  const db = getFirestore(app);
  return { auth: getAuth(app), sessionDevices: sessionDeviceStores(db) };
}

// Until staff authentication lands, the portal and sample data tools use only local emulators.
export function emulatorClient() {
  if (
    process.env.FIRESTORE_EMULATOR_HOST !== "127.0.0.1:8180" ||
    process.env.FIREBASE_AUTH_EMULATOR_HOST !== "127.0.0.1:9099"
  ) {
    throw new Error("Expected local Repasar Firestore and Auth emulators.");
  }
  return firebaseClient("demo-repasar");
}
