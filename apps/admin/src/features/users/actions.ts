"use server";

import { loadDirectory } from "./directory";

export async function nextAccounts(cursor: string) {
  if (typeof cursor !== "string" || !cursor || cursor.length > 4096)
    throw new Error("Invalid cursor");
  return loadDirectory(Date.now(), { cursor });
}

export async function findAccount(query: string) {
  if (typeof query !== "string" || !query.trim() || query.length > 320)
    return null;
  const { accounts } = await loadDirectory(Date.now(), {
    lookup: query.trim(),
  });
  return accounts[0] ?? null;
}
