import "server-only";
import { headers } from "next/headers";
import { forbidden } from "next/navigation";
import { cache } from "react";
import { authenticateStaff } from "./staff";

// Deduplicate checks only within the current React server request.
export const getCurrentUser = cache(async () => {
  const assertion = (await headers()).get("x-goog-iap-jwt-assertion");
  return authenticateStaff(process.env, assertion);
});

export async function requireCurrentUser() {
  const staff = await getCurrentUser();
  if (!staff) forbidden();
  return staff;
}
