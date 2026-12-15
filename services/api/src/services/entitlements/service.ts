import type { ServiceImpl } from "@connectrpc/connect";

import type { EntitlementsService } from "../../../gen/repasar/api/services/entitlements/v1/service_pb.js";

export function createEntitlementsService(): ServiceImpl<typeof EntitlementsService> {
  return {
    getEntitlements: () => ({}),
  };
}
