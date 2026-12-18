import "server-only";
import {
  emulatorClient,
  firebaseClient,
  uidSchema,
} from "@repasar/firebase-client";
import { SessionDevicesRepository } from "@repasar/user_repositories";
import { requireCurrentUser } from "../../lib/server/iap";
import { fakeDirectory } from "./fakes";
import type { Account } from "./model";

export type Directory = { accounts: Account[]; next?: string };

function liveClient() {
  const project = process.env.FIREBASE_PROJECT_ID;
  if (
    !project ||
    process.env.FIRESTORE_EMULATOR_HOST ||
    process.env.FIREBASE_AUTH_EMULATOR_HOST
  ) {
    throw new Error(
      "Real mode requires FIREBASE_PROJECT_ID and no emulator overrides.",
    );
  }
  return firebaseClient(project);
}

// Both the initial page and subsequent server actions pass through this guard.
export async function loadDirectory(
  now: number,
  options: { cursor?: string; lookup?: string; profile?: string } = {},
): Promise<Directory> {
  const staff = await requireCurrentUser();
  if (staff.source === "fixtures") {
    const accounts = fakeDirectory(now);
    return {
      accounts: options.lookup
        ? accounts.filter(
            (account) =>
              account.uid === options.lookup ||
              account.email === options.lookup,
          )
        : accounts,
    };
  }
  const { auth, sessionDevices } =
    staff.source === "emulator" ? emulatorClient() : liveClient();
  const repository = new SessionDevicesRepository(sessionDevices, () => now);
  const { cursor, lookup, profile } = options;
  const page = lookup ? undefined : await auth.listUsers(20, cursor);
  const users = page?.users ?? [];
  if (
    profile &&
    uidSchema.safeParse(profile).success &&
    !users.some((user) => user.uid === profile)
  ) {
    const match = await auth.getUsers([{ uid: profile }]);
    users.unshift(...match.users);
  }
  if (lookup) {
    const match = await auth.getUsers([
      lookup.includes("@")
        ? { email: lookup }
        : { uid: uidSchema.parse(lookup) },
    ]);
    users.push(...match.users);
  }
  const accounts = await Promise.all(
    users.map(
      async (user): Promise<Account> => ({
        uid: user.uid,
        name: user.displayName || user.email || "Invitado",
        email: user.email ?? null,
        method: user.providerData.some(
          (provider) => provider.providerId === "google.com",
        )
          ? "Google"
          : user.email
            ? "Correo"
            : "Invitado",
        created: Date.parse(user.metadata.creationTime),
        devices: await repository.list(user.uid),
      }),
    ),
  );
  return { accounts, next: page?.pageToken };
}
