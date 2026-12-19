import { Code, ConnectError, type ServiceImpl } from "@connectrpc/connect";
import { z } from "zod";
import type { BillingService } from "../../../gen/repasar/api/services/billing/v1/service_pb.js";
import type { Runtime } from "../../platform/runtime.js";
import { current } from "../../platform/auth.js";
import { invalid, unavailable } from "../../platform/errors.js";

export function createBillingService(
  runtime: Runtime,
): ServiceImpl<typeof BillingService> {
  const { billing } = runtime;
  return {
    getOffer({ bankId, productId }) {
      if (!billing.available) unavailable();
      const offer = billing.offer(bankId, productId);
      if (!offer) throw new ConnectError("Unknown offer", Code.NotFound);
      return offer;
    },
    async createCheckout({ bankId, productId, requestId }, context) {
      if (!billing.available) unavailable();
      const { uid } = current(context);
      if (!z.uuidv4().safeParse(requestId).success)
        invalid("Expected request UUID");
      const result = await billing.checkout({
        uid,
        requestId,
        bankId,
        productId,
      });
      switch (result.status) {
        case "not-on-sale":
          throw new ConnectError("Unknown offer", Code.NotFound);
        case "paid":
          throw new ConnectError("Already paid", Code.AlreadyExists);
        case "closed":
          throw new ConnectError(
            "Checkout unavailable",
            Code.FailedPrecondition,
          );
        case "open":
          return { orderId: result.orderId, checkoutUrl: result.url };
      }
    },
  };
}
