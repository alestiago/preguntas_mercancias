import { randomUUID } from "node:crypto";
import type { Stores } from "@repasar/firebase-client";
import { minute, type Clock } from "@repasar/ts-kit";
import { accountKind } from "../accounts/account-kind.ts";
import type {
  AuthClient,
  MailClient,
  MailMessage,
  WebCheckout,
} from "../clients.ts";
import {
  RecoveryCodesRepository,
  recoveryCodeLifetime,
  type RecoveryResult,
} from "./recovery-codes.ts";

export interface RecoveryClients {
  auth: AuthClient;
  /** Finds paid checkouts by receipt address. Without it recovery is unavailable. */
  webCheckout?: WebCheckout;
  /** Sends the code. Without it recovery is unavailable. */
  mail?: MailClient;
}

function codeMessage(to: string, code: string): MailMessage {
  return {
    to,
    subject: "Recupera tu compra en Repasar",
    text: `Tu código de recuperación es ${code}. Caduca en ${recoveryCodeLifetime / minute} minutos. Si no lo solicitaste, ignora este correo.`,
  };
}

/**
 * Receipt recovery: a guest who paid on the web and lost the account proves
 * the receipt address and moves the purchase to their new guest account.
 * Linked accounts use AccountLifecycleRepository.transferVerified instead.
 */
export class RecoveryRepository {
  private readonly codes: RecoveryCodesRepository;
  private readonly clients: RecoveryClients;

  constructor(
    stores: Stores,
    secret: Buffer,
    clients: RecoveryClients,
    clock?: Clock,
  ) {
    this.codes = new RecoveryCodesRepository(stores, secret, clock);
    this.clients = clients;
  }

  /** Whether receipts can be searched and codes sent. */
  get available() {
    return Boolean(this.clients.webCheckout && this.clients.mail);
  }

  /**
   * Emails a code to the receipt address of a paid checkout for `bankId`
   * when both the buyer and `targetUid` are guests. Returns the request ID
   * either way, so the answer never reveals a purchase or a delivery failure.
   */
  async start(input: {
    targetUid: string;
    email: string;
    bankId: string;
  }): Promise<string> {
    if (!this.available) throw new Error("Receipt recovery is not configured");
    const requestId = randomUUID();
    try {
      await this.deliverCode({ ...input, requestId });
    } catch {
      console.error("Recovery delivery failed");
    }
    return requestId;
  }

  /** Re-checks both accounts, then consumes the code. */
  async confirm(input: {
    requestId: string;
    targetUid: string;
    code: string;
  }): Promise<RecoveryResult> {
    const request = await this.codes.request(input.requestId);
    if (
      !request ||
      request.targetUid !== input.targetUid ||
      !(await this.isEnabledGuest(input.targetUid)) ||
      (request.ownerUid && !(await this.isEnabledGuest(request.ownerUid)))
    )
      return "invalid";
    return this.codes.confirm(request, input.code);
  }

  private async deliverCode({
    targetUid,
    email,
    bankId,
    requestId,
  }: {
    targetUid: string;
    email: string;
    bankId: string;
    requestId: string;
  }) {
    const { webCheckout, mail } = this.clients;
    if (!webCheckout || !mail || !(await this.isEnabledGuest(targetUid)))
      return;
    for (const { checkoutRef, receipt } of await webCheckout.findPaid(
      email,
      bankId,
    )) {
      const purchase = await this.codes.recoverable(
        checkoutRef,
        bankId,
        targetUid,
      );
      if (!purchase) continue;
      if (purchase.ownerUid && !(await this.isEnabledGuest(purchase.ownerUid)))
        continue;
      const code = await this.codes.issue({ ...purchase, targetUid, requestId });
      // Only the original receipt address receives the code.
      if (code) await mail.send(codeMessage(receipt, code));
      return;
    }
  }

  /** An enabled account with no linked provider, email or phone. */
  private async isEnabledGuest(uid: string) {
    const user = await this.clients.auth.getUser(uid);
    return !user.disabled && accountKind(user) === "guest";
  }
}
