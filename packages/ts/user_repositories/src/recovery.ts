import { createHmac, randomInt, timingSafeEqual } from "node:crypto";
import {
  Timestamp,
  recoveryAttemptLimit,
  uidSchema,
  type BillingStores,
  type RecoveryCodeDocument,
} from "@repasar/firebase-client";
import { eligible } from "./purchases.ts";
import { overlaps } from "./account-lifecycle.ts";

const minute = 60_000;

// The API must resolve and re-check these identities, including anonymous status,
// on both calls. Linked owners need transferVerified instead of receipt recovery.
type RecoveryRequest = {
  purchaseId: string;
  requestId?: string;
  ownerUid: string | null;
  targetUid: string;
};

export class RecoveryRepository {
  private readonly stores: BillingStores;
  private readonly secret: Buffer;
  private readonly clock: () => number;

  constructor(
    stores: BillingStores,
    secret: Buffer,
    clock: () => number = Date.now,
  ) {
    if (secret.length < 32)
      throw new Error("Recovery requires a server secret of at least 32 bytes");
    this.stores = stores;
    this.secret = Buffer.from(secret);
    this.clock = clock;
  }

  private digest(request: RecoveryRequest, issuedAt: Timestamp, code: string) {
    return createHmac("sha256", this.secret)
      .update(
        JSON.stringify([
          request.purchaseId,
          request.ownerUid,
          request.targetUid,
          issuedAt.toMillis(),
          code,
        ]),
      )
      .digest();
  }

  /** Only the trusted receipt email sender receives the returned code. */
  issue(request: RecoveryRequest) {
    uidSchema.parse(request.targetUid);
    const code = randomInt(100_000_000).toString().padStart(8, "0");
    return this.stores.runTransaction(async (reader, writer) => {
      const purchase = await reader.purchases.getById(request.purchaseId);
      const previous = await reader.recoveryCodes.get(request.purchaseId);
      const now = this.clock();
      if (
        !purchase ||
        purchase.provider !== "stripe" ||
        !eligible(purchase, now) ||
        purchase.uid !== request.ownerUid ||
        purchase.uid === request.targetUid ||
        (previous && now - previous.issuedAt.toMillis() < minute)
      )
        return null;
      const issuedAt = Timestamp.fromMillis(now);
      const challenge: RecoveryCodeDocument = {
        purchaseId: request.purchaseId,
        ...(request.requestId ? { requestId: request.requestId } : {}),
        ownerUid: purchase.uid,
        targetUid: request.targetUid,
        codeHash: this.digest(request, issuedAt, code).toString("hex"),
        issuedAt,
        expiresAt: Timestamp.fromMillis(
          Math.min(now + 10 * minute, purchase.expiresAt.toMillis()),
        ),
        attempts: 0,
        usedAt: null,
      };
      writer.recoveryCodes.set(challenge);
      return code;
    });
  }

  confirm(request: RecoveryRequest, code: string) {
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
        return "invalid" as const;
      if (
        !timingSafeEqual(
          this.digest(request, challenge.issuedAt, code),
          Buffer.from(challenge.codeHash, "hex"),
        )
      ) {
        // Returning instead of throwing commits the failed attempt.
        writer.recoveryCodes.set({
          ...challenge,
          attempts: challenge.attempts + 1,
        });
        return "invalid" as const;
      }
      const purchase = await reader.purchases.getById(request.purchaseId);
      if (
        !purchase ||
        purchase.uid !== challenge.ownerUid ||
        purchase.provider !== "stripe" ||
        !eligible(purchase, now)
      )
        return "invalid" as const;
      const conflict = await overlaps(reader, request.targetUid, purchase, now);
      writer.recoveryCodes.set({
        ...challenge,
        usedAt: Timestamp.fromMillis(now),
      });
      if (conflict) return "review" as const;
      writer.purchases.setOwner(purchase, request.targetUid);
      return "recovered" as const;
    });
  }
}
