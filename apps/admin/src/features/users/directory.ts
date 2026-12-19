import "server-only";
import { emulatorClient, projectClient } from "@repasar/firebase-client";
import {
  AccountDirectoryRepository,
  type AccountOverview,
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
  const repository = new AccountDirectoryRepository(stores, auth, () => now);
  const { cursor, lookup, profile } = options;
  const page = lookup
    ? { accounts: await repository.find(lookup), next: undefined }
    : await repository.list({ cursor });
  const accounts = page.accounts;
  // The profile being viewed stays listed even when it is on another page.
  if (profile && !accounts.some((account) => account.uid === profile)) {
    const account = await repository.get(profile);
    if (account) accounts.unshift(account);
  }
  return { accounts: accounts.map(display), next: page.next };
}

function display(account: AccountOverview): Account {
  const { displayName, ...rest } = account;
  return { ...rest, name: displayName || account.email || "Invitado" };
}
