import { fastifyConnectPlugin } from "@connectrpc/connect-fastify";
import { fastify } from "fastify";

import { routes } from "./connect.js";

export async function createServer() {
  const server = fastify();
  await server.register(fastifyConnectPlugin, { routes });

  server.get("/health", () => ({}));
  // Do not acknowledge payment events before fulfillment is implemented.
  server.post("/webhooks/stripe", (_request, reply) => reply.code(501).send());

  return server;
}
