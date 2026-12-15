import type { ServiceImpl } from "@connectrpc/connect";

import type { BillingService } from "../../../gen/repasar/api/services/billing/v1/service_pb.js";

export function createBillingService(): ServiceImpl<typeof BillingService> {
  return {
    getOffer: () => ({}),
    createCheckout: () => ({}),
  };
}
