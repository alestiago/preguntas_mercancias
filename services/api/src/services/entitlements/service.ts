import type { ServiceImpl } from "@connectrpc/connect";
import type { EntitlementsService } from "../../../gen/repasar/api/services/entitlements/v1/service_pb.js";
import { current, invalid } from "../../platform/auth.js";
import type { Runtime } from "../../platform/runtime.js";

export function createEntitlementsService(
  runtime: Runtime,
): ServiceImpl<typeof EntitlementsService> {
  return {
    async getEntitlements({ bankId }, context) {
      if (!/^[a-z0-9_-]{1,128}$/.test(bankId)) invalid("Expected a bank ID");
      const purchase = await runtime.purchases.activePremium(
        current(context).uid,
        bankId,
      );
      return {
        bankId,
        grants: purchase
          ? [
              {
                productId: purchase.productId,
                purchaseId: purchase.id,
                paidAtMs: BigInt(purchase.paidAt),
                expiresAtMs: BigInt(purchase.expiresAt),
              },
            ]
          : [],
      };
    },
  };
}
