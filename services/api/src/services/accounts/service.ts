import { Code, ConnectError, type ServiceImpl } from "@connectrpc/connect";
import { purchaseIdSchema } from "@repasar/firebase-client";
import type { AccountsService } from "../../../gen/repasar/api/services/accounts/v1/service_pb.js";
import {
  current,
  invalid,
  freshIdentity,
  unauthenticated,
  cookieName,
  cookieFlags,
} from "../../platform/auth.js";
import type { Runtime } from "../../platform/runtime.js";

export function createAccountsService(
  runtime: Runtime,
): ServiceImpl<typeof AccountsService> {
  return {
    async deleteAccount({ confirm }, context) {
      if (!confirm) invalid("Explicit deletion confirmation required");
      const { uid } = current(context);
      if ((await freshIdentity(runtime, context)).uid !== uid)
        unauthenticated();
      // Stop new sign-ins before unlinking financial records. Never re-enable a partially deleted account.
      await runtime.firebase.auth.updateUser(uid, { disabled: true });
      await runtime.lifecycle.detachAccount(uid);
      await runtime.firebase.auth.deleteUser(uid);
      context.responseHeader.set(
        "set-cookie",
        cookieName + "=; " + cookieFlags + "; Max-Age=0",
      );
      return {};
    },
    async transferPurchase({ purchaseId, consent }, context) {
      if (!consent || !purchaseIdSchema.safeParse(purchaseId).success)
        invalid("Purchase ID and consent required");
      const { uid } = current(context);
      const recipient = await freshIdentity(runtime, context);
      const source = await freshIdentity(
        runtime,
        context,
        "x-repasar-source-token",
      );
      if (recipient.uid !== uid || source.uid === uid) unauthenticated();
      const result = await runtime.lifecycle.transferVerified(
        purchaseId,
        source.uid,
        uid,
      );
      if (result === "ineligible")
        throw new ConnectError(
          "Purchase not eligible",
          Code.FailedPrecondition,
        );
      return { requiresReview: result === "review" };
    },
  };
}
