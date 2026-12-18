import "server-only";
import {
  emulatorClient,
  projectClient,
  uidSchema,
} from "@repasar/firebase-client";
import {
  AccountSessionsRepository,
  accountKind,
} from "@repasar/user-repositories";
import { dataSource } from "../../lib/server/environment";
import { requireCurrentUser } from "../../lib/server/iap";
import { fakeDirectory } from "./fakes";
import type { Account } from "./model";

export type Directory = { accounts: Account[]; next?: string };

// Both the initial page and subsequent server actions pass through this guard.
export async function loadDirectory(
  now: number,
  options: { cursor?: string; lookup?: string; profile?: string } = {},
): Promise<Directory> {
  await requireCurrentUser();
  const source = dataSource(process.env);
  if (source === "fixtures") {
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
  const { auth, stores } =
    source === "emulator"
      ? emulatorClient()
      : projectClient(process.env.FIREBASE_PROJECT_ID);
  const repository = new AccountSessionsRepository(stores, () => now);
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
    users.map(async (user): Promise<Account> => ({
      uid: user.uid,
      name: user.displayName || user.email || "Invitado",
      email: user.email ?? null,
      kind: accountKind(user),
      created: Date.parse(user.metadata.creationTime),
      devices: await repository.list(user.uid),
    })),
  );
  return { accounts, next: page?.pageToken };
}
