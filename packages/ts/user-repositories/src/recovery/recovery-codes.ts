import {
  Timestamp,
  recoveryAttemptLimit,
  uidSchema,
  type RecoveryCodeDocument,
  type Stores,
} from "@repasar/firebase-client";
import { minute, type Clock } from "@repasar/ts-kit";
import {
  constantTimeEquals,
  hmacParts,
  randomDigits,
} from "@repasar/ts-kit/node";
import { eligible, overlaps, transferable } from "../premium.ts";
import { StoreRepository } from "../store-repository.ts";

// The attempt limit, `recoveryAttemptLimit`, lives in the Firestore schema,
// which enforces it.

/** How long a code stays valid. It also ends with the purchase's Premium. */
export const recoveryCodeLifetime = 10 * minute;

/** How long a purchase waits before another code can be issued for it. */
export const recoveryReissueDelay = minute;

const codeDigits = 8;

// RecoveryRepository resolves and re-checks these identities, including guest status,
// on both calls. Linked owners need transferVerified instead of receipt recovery.
export type RecoveryRequest = {
  purchaseId: string;
  requestId?: string;
  ownerUid: string | null;
  targetUid: string;
};

export type RecoveryResult =
  | "recovered"
  /** The recipient already holds a current grant for the bank. Nothing moved. */
  | "review"
  | "invalid";

/**
 * Recovery challenges in Firestore. It trusts the identities it is given:
 * the API uses RecoveryRepository, which checks them first.
 */
export class RecoveryCodesRepository extends StoreRepository {
  private readonly secret: Buffer;

  constructor(stores: Stores, secret: Buffer, clock?: Clock) {
    if (secret.length < 32)
      throw new Error("Recovery requires a server secret of at least 32 bytes");
    super(stores, clock);
    this.secret = Buffer.from(secret);
  }

  /**
   * The current owner of the eligible purchase paid through `checkoutRef` for
   * `bankId`, or null. Null as well when `targetUid` already owns it.
   */
  async recoverable(checkoutRef: string, bankId: string, targetUid: string) {
    const order = await this.stores.reader.orders.byCheckout(checkoutRef);
    if (!order?.purchaseId || order.bankId !== bankId) return null;
    const purchase = await this.stores.reader.purchases.getById(
      order.purchaseId,
    );
    if (
      !purchase ||
      purchase.uid === targetUid ||
      !eligible(purchase, this.clock())
    )
      return null;
    return { purchaseId: order.purchaseId, ownerUid: purchase.uid };
  }

  /** The request a challenge was issued for, or null. */
  async request(requestId: string): Promise<RecoveryRequest | null> {
    const code = await this.stores.reader.recoveryCodes.byRequest(requestId);
    if (!code) return null;
    const { purchaseId, ownerUid, targetUid } = code;
    return { purchaseId, ownerUid, targetUid, requestId };
  }

  /** Only the trusted receipt email sender receives the returned code. */
  issue(request: RecoveryRequest) {
    uidSchema.parse(request.targetUid);
    const code = randomDigits(codeDigits);
    return this.stores.runTransaction(async (reader, writer) => {
      const purchase = await reader.purchases.getById(request.purchaseId);
      const previous = await reader.recoveryCodes.get(request.purchaseId);
      const now = this.clock();
      if (
        !purchase ||
        !transferable(purchase, now) ||
        purchase.uid !== request.ownerUid ||
        purchase.uid === request.targetUid ||
        (previous &&
          now - previous.issuedAt.toMillis() < recoveryReissueDelay)
      )
        return null;
      const issuedAt = Timestamp.fromMillis(now);
      const challenge: RecoveryCodeDocument = {
        purchaseId: request.purchaseId,
        ...(request.requestId ? { requestId: request.requestId } : {}),
        ownerUid: purchase.uid,
        targetUid: request.targetUid,
        codeHash: this.codeHash(request, issuedAt, code),
        issuedAt,
        expiresAt: Timestamp.fromMillis(
          Math.min(now + recoveryCodeLifetime, purchase.expiresAt.toMillis()),
        ),
        attempts: 0,
        usedAt: null,
      };
      writer.recoveryCodes.set(challenge);
      return code;
    });
  }

  confirm(request: RecoveryRequest, code: string): Promise<RecoveryResult> {
    return this.stores.runTransaction(async (reader, writer) => {
      const challenge = await reader.recoveryCodes.get(request.purchaseId);
      const now = this.clock();
      if (
        !challenge ||
        challenge.requestId !== request.requestId ||
        challenge.targetUid !== request.targetUid ||
        challenge.ownerUid !== request.ownerUid ||
        challenge.usedAt ||
        challenge.attempts >= recoveryAttemptLimit ||
        now < challenge.issuedAt.toMillis() ||
        now >= challenge.expiresAt.toMillis()
      )
        return "invalid";
      if (
        !constantTimeEquals(
          this.codeHash(request, challenge.issuedAt, code),
          challenge.codeHash,
        )
      ) {
        // Returning instead of throwing commits the failed attempt.
        writer.recoveryCodes.set({
          ...challenge,
          attempts: challenge.attempts + 1,
        });
        return "invalid";
      }
      const purchase = await reader.purchases.getById(request.purchaseId);
      if (
        !purchase ||
        purchase.uid !== challenge.ownerUid ||
        !transferable(purchase, now)
      )
        return "invalid";
      const conflict = await overlaps(reader, request.targetUid, purchase, now);
      writer.recoveryCodes.set({
        ...challenge,
        usedAt: Timestamp.fromMillis(now),
      });
      if (conflict) return "review";
      writer.purchases.setOwner(purchase, request.targetUid);
      return "recovered";
    });
  }

  /** Binds the code to its purchase, both accounts and the time it was issued. */
  private codeHash(request: RecoveryRequest, issuedAt: Timestamp, code: string) {
    return hmacParts(
      this.secret,
      request.purchaseId,
      request.ownerUid,
      request.targetUid,
      issuedAt.toMillis(),
      code,
    ).toString("hex");
  }
}
