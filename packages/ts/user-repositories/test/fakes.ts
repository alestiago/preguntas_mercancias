import type {
  AuthClient,
  AuthDirectoryClient,
  AuthUserRecord,
  Checkout,
  CheckoutRequest,
  MailClient,
  MailMessage,
  PaidCheckout,
  PaymentEvent,
  PaymentNotifications,
  WebCheckout,
} from "../src/index.ts";

/** Firebase Auth in memory, in creation order. Every write is recorded in `calls`. */
export class FakeAuth implements AuthClient, AuthDirectoryClient {
  readonly users = new Map<string, AuthUserRecord>();
  readonly calls: string[] = [];

  /** Adds a guest, or the account `changes` describe. */
  add(uid: string, changes: Partial<AuthUserRecord> = {}) {
    this.users.set(uid, {
      uid,
      disabled: false,
      providerData: [],
      metadata: { creationTime: new Date(0).toUTCString() },
      ...changes,
    });
    return uid;
  }

  async getUser(uid: string) {
    const user = this.users.get(uid);
    if (!user) throw new Error("auth/user-not-found");
    return user;
  }

  async updateUser(uid: string, { disabled }: { disabled: boolean }) {
    this.calls.push(`update ${uid} disabled=${disabled}`);
    const user = await this.getUser(uid);
    this.users.set(uid, { ...user, disabled });
  }

  async deleteUser(uid: string) {
    this.calls.push(`delete ${uid}`);
    await this.getUser(uid);
    this.users.delete(uid);
  }

  /** The page token is the index of the next user. */
  async listUsers(maxResults = 1000, pageToken = "0") {
    const all = [...this.users.values()];
    const start = Number(pageToken);
    const end = start + maxResults;
    return {
      users: all.slice(start, end),
      pageToken: end < all.length ? String(end) : undefined,
    };
  }

  async getUsers(identifiers: ({ uid: string } | { email: string })[]) {
    const users = [...this.users.values()].filter((user) =>
      identifiers.some((id) =>
        "uid" in id ? id.uid === user.uid : id.email === user.email,
      ),
    );
    return { users };
  }
}

/** A web checkout provider that opens one checkout per order. */
export class FakeCheckout implements WebCheckout {
  readonly opened: CheckoutRequest[] = [];
  /** What `findPaid` answers. */
  paid: PaidCheckout[] = [];
  /** Whether checkouts can no longer be paid. */
  closed = false;

  async open(request: CheckoutRequest): Promise<Checkout | null> {
    this.opened.push(request);
    if (this.closed) return null;
    const ref = request.checkoutRef ?? "cs_" + request.orderId;
    return { ref, url: "https://pay.example/" + ref };
  }

  async findPaid() {
    return this.paid;
  }
}

export class FakeMail implements MailClient {
  readonly sent: MailMessage[] = [];

  async send(message: MailMessage) {
    this.sent.push(message);
  }

  /** The code in the last message. */
  get code() {
    return this.sent.at(-1)?.text.match(/\d{8}/)?.[0];
  }
}

/** Stripe notifications whose body is the event itself, and authentic unless the header says otherwise. */
export const fakeNotifications: PaymentNotifications = {
  provider: "stripe",
  verify(body, headers) {
    if (headers["x-forged"]) return null;
    return JSON.parse(body.toString()) as PaymentEvent;
  },
};
