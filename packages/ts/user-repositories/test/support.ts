import { test } from "node:test";

/** A test that needs the local Firestore emulator, skipped without it. */
export const integration = process.env.FIRESTORE_EMULATOR_HOST
  ? test
  : test.skip;
