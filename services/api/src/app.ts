import { fastifyConnectPlugin } from "@connectrpc/connect-fastify";
import cors from "@fastify/cors";
import rateLimit from "@fastify/rate-limit";
import { fastify } from "fastify";
import { RecoveryService } from "../gen/repasar/api/services/recovery/v1/service_pb.js";
import { routes } from "./connect.js";
import { guard } from "./platform/auth.js";
import { runtime, environment, type Options } from "./platform/runtime.js";
import { registerPaymentWebhook } from "./platform/payments/webhook.js";

export async function createServer(options: Options = environment()) {
  const server = fastify();
  const api = runtime(options);
  await server.register(cors, {
    origin: api.origins,
    credentials: true,
    methods: ["POST", "OPTIONS"],
    allowedHeaders: [
      "Content-Type",
      "Connect-Protocol-Version",
      "Connect-Timeout-Ms",
      "Authorization",
      "X-Repasar-Source-Token",
      "X-User-Agent",
    ],
  });
  await server.register(rateLimit, { global: false });
  const recoveryLimit = server.rateLimit({ max: 10, timeWindow: "1 minute" });
  server.addHook("onRequest", async (request, reply) => {
    if (
      request.method === "POST" &&
      request.url.startsWith(`/${RecoveryService.typeName}/`)
    )
      await recoveryLimit.call(server, request, reply);
  });
  await server.register(fastifyConnectPlugin, {
    routes: (router) => routes(router, api),
    interceptors: [guard(api)],
    grpc: false,
    grpcWeb: false,
    readMaxBytes: 16384,
  });
  server.get("/health", () => ({}));
  registerPaymentWebhook(server, api);
  return server;
}
