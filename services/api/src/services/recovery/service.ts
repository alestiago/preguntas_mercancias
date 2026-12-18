import { randomUUID } from "node:crypto";
import { Code, ConnectError, type ServiceImpl } from "@connectrpc/connect";
import { z } from "zod";
import type { RecoveryService } from "../../../gen/repasar/api/services/recovery/v1/service_pb.js";
import { current, invalid, unavailable } from "../../platform/auth.js";
import type { Runtime } from "../../platform/runtime.js";

async function guest(runtime: Runtime, uid: string) {
  const account = await runtime.firebase.auth.getUser(uid);
  return (
    !account.disabled &&
    !account.email &&
    !account.phoneNumber &&
    account.providerData.length === 0
  );
}

async function start(
  runtime: Runtime,
  targetUid: string,
  email: string,
  bankId: string,
  requestId: string,
) {
  const { billing, sendCode } = runtime;
  if (!billing || !sendCode) unavailable();
  if (!(await guest(runtime, targetUid))) return;
  const sessions = await billing.stripe.checkout.sessions.list({
    status: "complete",
    customer_details: { email },
    limit: 100,
  });
  for (const session of sessions.data) {
    const receipt = session.customer_details?.email;
    if (
      !receipt ||
      receipt.toLowerCase() !== email.toLowerCase() ||
      session.payment_status !== "paid" ||
      session.metadata?.bankId !== bankId
    )
      continue;
    const order = await runtime.firebase.billing.reader.orders.byCheckout(
      session.id,
    );
    if (!order?.purchaseId || order.bankId !== bankId) continue;
    const purchase = await runtime.firebase.purchases.reader.getById(
      order.purchaseId,
    );
    if (
      !purchase ||
      purchase.uid === targetUid ||
      purchase.refundedAt ||
      purchase.expiresAt.toMillis() <= runtime.clock()
    )
      continue;
    if (purchase.uid && !(await guest(runtime, purchase.uid))) continue;
    const code = await runtime.recovery.issue({
      purchaseId: order.purchaseId,
      ownerUid: purchase.uid,
      targetUid,
      requestId,
    });
    if (code) await sendCode(receipt, code);
    return;
  }
}

export function createRecoveryService(
  runtime: Runtime,
): ServiceImpl<typeof RecoveryService> {
  return {
    async startRecovery({ email, bankId }, context) {
      if (!z.email().safeParse(email).success || bankId !== "mercancias")
        invalid("Invalid recovery details");
      if (!runtime.billing || !runtime.sendCode) unavailable();
      const requestId = randomUUID();
      // The public result does not disclose eligibility or mail delivery.
      try {
        await start(runtime, current(context).uid, email, bankId, requestId);
      } catch {
        console.error("Recovery delivery failed");
      }
      return { requestId };
    },
    async confirmRecovery({ requestId, code, confirm }, context) {
      if (
        !confirm ||
        !z.uuid().safeParse(requestId).success ||
        !/^\d{8}$/.test(code)
      )
        invalid("Invalid confirmation");
      const failure = new ConnectError(
        "Invalid or expired recovery code",
        Code.PermissionDenied,
      );
      const targetUid = current(context).uid;
      const request =
        await runtime.firebase.billing.reader.recoveryCodes.byRequest(
          requestId,
        );
      if (
        !request ||
        request.targetUid !== targetUid ||
        !(await guest(runtime, targetUid)) ||
        (request.ownerUid && !(await guest(runtime, request.ownerUid)))
      )
        throw failure;
      const { purchaseId, ownerUid } = request;
      const status = await runtime.recovery.confirm(
        { purchaseId, ownerUid, targetUid, requestId },
        code,
      );
      if (status === "invalid") throw failure;
      return { requiresReview: status === "review" };
    },
  };
}
