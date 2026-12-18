import { getApps, initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";
import { z } from "zod";
import { stores } from "./stores.ts";

export { Timestamp } from "firebase-admin/firestore";
export * from "./ids.ts";
export * from "./limits.ts";
export * from "./account-sessions.ts";
export * from "./purchases.ts";
export * from "./orders.ts";
export * from "./recovery-codes.ts";
export * from "./stores.ts";

export function firebaseClient(projectId: string) {
  const name = "repasar-" + projectId;
  const app =
    getApps().find((app) => app.name === name) ??
    initializeApp({ projectId }, name);
  return { auth: getAuth(app), stores: stores(getFirestore(app)) };
}
export type FirebaseClient = ReturnType<typeof firebaseClient>;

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

// A deployed project never runs with emulator overrides, which would mix local and real data.
export function projectClient(projectId: string | undefined) {
  if (
    process.env.FIRESTORE_EMULATOR_HOST ||
    process.env.FIREBASE_AUTH_EMULATOR_HOST
  )
    throw new Error("Unexpected emulator configuration");
  return firebaseClient(z.string().min(1).parse(projectId));
}
