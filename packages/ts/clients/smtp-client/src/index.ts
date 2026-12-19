import { createTransport, type Transporter } from "nodemailer";
import type { MailClient, MailMessage } from "@repasar/user-repositories";

/** Mail over SMTP with TLS (`smtps://user:password@host`), sent from `from`. */
export function smtpClient({ url, from }: { url: string; from: string }) {
  return new SmtpClient(createTransport({ url, requireTLS: true }), from);
}

/** The only code that imports nodemailer. */
export class SmtpClient implements MailClient {
  private readonly transport: Transporter;
  private readonly from: string;

  constructor(transport: Transporter, from: string) {
    this.transport = transport;
    this.from = from;
  }

  async send({ to, subject, text }: MailMessage) {
    await this.transport.sendMail({ from: this.from, to, subject, text });
  }
}
