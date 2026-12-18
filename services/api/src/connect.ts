import type { ConnectRouter } from "@connectrpc/connect";
import { AccountsService } from "../gen/repasar/api/services/accounts/v1/service_pb.js";
import { BillingService } from "../gen/repasar/api/services/billing/v1/service_pb.js";
import { EntitlementsService } from "../gen/repasar/api/services/entitlements/v1/service_pb.js";
import { SessionsService } from "../gen/repasar/api/services/sessions/v1/service_pb.js";
import { RecoveryService } from "../gen/repasar/api/services/recovery/v1/service_pb.js";
import { createAccountsService } from "./services/accounts/service.js";
import { createBillingService } from "./services/billing/service.js";
import { createEntitlementsService } from "./services/entitlements/service.js";
import { createSessionsService } from "./services/sessions/service.js";
import { createRecoveryService } from "./services/recovery/service.js";
import type { Runtime } from "./platform/runtime.js";

export function routes(router: ConnectRouter, runtime: Runtime) {
  router.service(BillingService, createBillingService(runtime));
  router.service(EntitlementsService, createEntitlementsService(runtime));
  router.service(SessionsService, createSessionsService(runtime));
  router.service(AccountsService, createAccountsService(runtime));
  router.service(RecoveryService, createRecoveryService(runtime));
}
