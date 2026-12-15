import type { ServiceImpl } from "@connectrpc/connect";

import type { SessionsService } from "../../../gen/repasar/api/services/sessions/v1/service_pb.js";

export function createSessionsService(): ServiceImpl<typeof SessionsService> {
  return {
    open: () => ({}),
    replace: () => ({}),
    current: () => ({}),
    list: () => ({}),
    revoke: () => ({}),
  };
}
