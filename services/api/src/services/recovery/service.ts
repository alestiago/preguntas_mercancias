import { Code, ConnectError, type ServiceImpl } from "@connectrpc/connect";
import { isBankId } from "@repasar/user-repositories";
import { z } from "zod";
import type { RecoveryService } from "../../../gen/repasar/api/services/recovery/v1/service_pb.js";
import { current } from "../../platform/auth.js";
import { invalid, unavailable } from "../../platform/errors.js";
import type { Runtime } from "../../platform/runtime.js";

export function createRecoveryService(
  runtime: Runtime,
): ServiceImpl<typeof RecoveryService> {
  const { recovery } = runtime;
  return {
    async startRecovery({ email, bankId }, context) {
      if (!z.email().safeParse(email).success || !isBankId(bankId))
        invalid("Invalid recovery details");
      if (!recovery.available) unavailable();
      // The same answer whether or not a code was sent.
      const requestId = await recovery.start({
        targetUid: current(context).uid,
        email,
        bankId,
      });
      return { requestId };
    },
    async confirmRecovery({ requestId, code, confirm }, context) {
      if (
        !confirm ||
        !z.uuid().safeParse(requestId).success ||
        !/^\d{8}$/.test(code)
      )
        invalid("Invalid confirmation");
      const status = await recovery.confirm({
        requestId,
        targetUid: current(context).uid,
        code,
      });
      if (status === "invalid")
        throw new ConnectError(
          "Invalid or expired recovery code",
          Code.PermissionDenied,
        );
      return { requiresReview: status === "review" };
    },
  };
}
