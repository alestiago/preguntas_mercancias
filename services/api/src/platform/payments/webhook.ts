import type { FastifyInstance } from "fastify";
import type { Runtime } from "../runtime.js";

const statuses = {
  "unknown-provider": 404,
  // A known provider that is not configured: the delivery can be retried later.
  unconfigured: 503,
  rejected: 400,
  applied: 204,
} as const;

/** `POST /webhooks/<provider>`: hands each delivery to the billing repository. */
export function registerPaymentWebhook(
  server: FastifyInstance,
  runtime: Runtime,
) {
  server.register(async (webhook) => {
    // Providers sign the original bytes, so keep the body unparsed.
    webhook.removeContentTypeParser("application/json");
    webhook.addContentTypeParser(
      "application/json",
      { parseAs: "buffer" },
      (_, body, done) => done(null, body),
    );
    webhook.post<{ Body: Buffer | undefined; Params: { provider: string } }>(
      "/webhooks/:provider",
      async (request, reply) => {
        try {
          const result = await runtime.billing.receive(
            request.params.provider,
            request.body ?? Buffer.alloc(0),
            request.headers,
          );
          return reply.code(statuses[result]).send();
        } catch {
          // Non-success asks the provider to retry, including refunds received before payment.
          return reply.code(500).send();
        }
      },
    );
  });
}
