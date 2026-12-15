import type { ConnectRouter } from "@connectrpc/connect";

import { BillingService } from "../gen/repasar/api/services/billing/v1/service_pb.js";
import { EntitlementsService } from "../gen/repasar/api/services/entitlements/v1/service_pb.js";
import { SessionsService } from "../gen/repasar/api/services/sessions/v1/service_pb.js";
import { createBillingService } from "./services/billing/service.js";
import { createEntitlementsService } from "./services/entitlements/service.js";
import { createSessionsService } from "./services/sessions/service.js";

export function routes(router: ConnectRouter) {
  router.service(BillingService, createBillingService());
  router.service(EntitlementsService, createEntitlementsService());
  router.service(SessionsService, createSessionsService());
}
