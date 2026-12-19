import assert from "node:assert/strict";
import { test } from "node:test";
import type { Transporter } from "nodemailer";
import { SmtpClient } from "../src/index.ts";

test("mail goes out from the configured sender", async () => {
  const sent: object[] = [];
  const transport = {
    sendMail: async (message: object) => {
      sent.push(message);
    },
  } as unknown as Transporter;
  await new SmtpClient(transport, "Repasar <hola@repasar.es>").send({
    to: "buyer@example.com",
    subject: "Asunto",
    text: "Texto",
  });
  assert.deepEqual(sent, [
    {
      from: "Repasar <hola@repasar.es>",
      to: "buyer@example.com",
      subject: "Asunto",
      text: "Texto",
    },
  ]);
});
