import { uidSchema, type Stores } from "@repasar/firebase-client";
import { systemClock, type Clock } from "@repasar/ts-kit";
import type { AuthDirectoryClient, AuthUserRecord } from "../clients.ts";
import type { AccountOverview } from "../model.ts";
import { accountKind } from "./account-kind.ts";
import { AccountSessionsRepository } from "./account-sessions.ts";

/** One page of accounts. Pass `next` back as `cursor` for the following one. */
export type AccountPage = { accounts: AccountOverview[]; next?: string };

/** Read-only: Firebase Auth users with their devices, for the admin portal. */
export class AccountDirectoryRepository {
  private readonly auth: AuthDirectoryClient;
  private readonly sessions: AccountSessionsRepository;

  constructor(
    stores: Stores,
    auth: AuthDirectoryClient,
    clock: Clock = systemClock,
  ) {
    this.auth = auth;
    this.sessions = new AccountSessionsRepository(stores, clock);
  }

  /** One page of accounts in Firebase Auth order. */
  async list({
    cursor,
    size = 20,
  }: { cursor?: string; size?: number } = {}): Promise<AccountPage> {
    const page = await this.auth.listUsers(size, cursor);
    return {
      accounts: await this.overviews(page.users),
      next: page.pageToken,
    };
  }

  /** The account with this email or UID. Empty when there is none or the UID is malformed. */
  async find(query: string): Promise<AccountOverview[]> {
    if (query.includes("@"))
      return this.overviews(
        (await this.auth.getUsers([{ email: query }])).users,
      );
    const account = await this.get(query);
    return account ? [account] : [];
  }

  /** The account with this UID, or null. */
  async get(uid: string): Promise<AccountOverview | null> {
    if (!uidSchema.safeParse(uid).success) return null;
    const { users } = await this.auth.getUsers([{ uid }]);
    const [account] = await this.overviews(users);
    return account ?? null;
  }

  private overviews(users: AuthUserRecord[]) {
    return Promise.all(
      users.map(
        async (user): Promise<AccountOverview> => ({
          uid: user.uid,
          displayName: user.displayName || null,
          email: user.email ?? null,
          kind: accountKind(user),
          created: Date.parse(user.metadata.creationTime),
          devices: await this.sessions.list(user.uid),
        }),
      ),
    );
  }
}
