import { randomUUID } from "node:crypto";
import { Code, ConnectError, type ServiceImpl } from "@connectrpc/connect";
import { z } from "zod";
import { accountKind } from "@repasar/user-repositories";
import type { RecoveryService } from "../../../gen/repasar/api/services/recovery/v1/service_pb.js";
import { current } from "../../platform/auth.js";
import { isBank } from "../../platform/catalog.js";
import { invalid, unavailable } from "../../platform/errors.js";
import type { Runtime } from "../../platform/runtime.js";

async function guest(runtime: Runtime, uid: string) {
  const account = await runtime.auth.getUser(uid);
  return !account.disabled && accountKind(account) === "guest";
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
    const purchase = await runtime.recovery.recoverable(
      session.id,
      bankId,
      targetUid,
    );
    if (!purchase) continue;
    if (purchase.ownerUid && !(await guest(runtime, purchase.ownerUid)))
      continue;
    const code = await runtime.recovery.issue({
      ...purchase,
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
      if (!z.email().safeParse(email).success || !isBank(bankId))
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
      const request = await runtime.recovery.request(requestId);
      if (
        !request ||
        request.targetUid !== targetUid ||
        !(await guest(runtime, targetUid)) ||
        (request.ownerUid && !(await guest(runtime, request.ownerUid)))
      )
        throw failure;
      const status = await runtime.recovery.confirm(request, code);
      if (status === "invalid") throw failure;
      return { requiresReview: status === "review" };
    },
  };
}
