import type { ServiceImpl } from "@connectrpc/connect";
import { bankIdSchema } from "@repasar/firebase-client";
import type { EntitlementsService } from "../../../gen/repasar/api/services/entitlements/v1/service_pb.js";
import { current } from "../../platform/auth.js";
import { invalid } from "../../platform/errors.js";
import type { Runtime } from "../../platform/runtime.js";

export function createEntitlementsService(
  runtime: Runtime,
): ServiceImpl<typeof EntitlementsService> {
  return {
    async getEntitlements({ bankId }, context) {
      // An empty bank asks for every bank the account holds Premium in.
      if (bankId && !bankIdSchema.safeParse(bankId).success)
        invalid("Expected a bank ID");
      const purchases = await runtime.purchases.activePremiums(
        current(context).uid,
        bankId || undefined,
      );
      return {
        bankId,
        grants: purchases.map((purchase) => ({
          bankId: purchase.bankId,
          productId: purchase.productId,
          purchaseId: purchase.id,
          paidAtMs: BigInt(purchase.paidAt),
          expiresAtMs: BigInt(purchase.expiresAt),
        })),
      };
    },
  };
}
