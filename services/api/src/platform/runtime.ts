import { randomBytes } from "node:crypto";
import {
  emulatorClient,
  projectClient,
  type FirebaseClient,
} from "@repasar/firebase-client";
import { smtpClient } from "@repasar/smtp-client";
import { stripeClient } from "@repasar/stripe-client";
import {
  AccountLifecycleRepository,
  AccountSessionsRepository,
  BillingRepository,
  PurchasesRepository,
  RecoveryRepository,
  type MailClient,
  type PaymentNotifications,
  type WebCheckout,
  type WebPrices,
} from "@repasar/user-repositories";
import { systemClock, type Clock } from "@repasar/ts-kit";
import { z } from "zod";
import { parseWebPrices } from "./payments/web-prices.js";

export interface Options {
  firebase: FirebaseClient;
  secret: Buffer;
  origins: string[];
  clock?: Clock;
  webCheckout?: WebCheckout;
  prices?: WebPrices;
  paymentNotifications?: PaymentNotifications[];
  mail?: MailClient;
}

// Services reach Firestore, payment providers and mail only through the
// repositories (ADR 0015). `auth` stays for authentication.
export function runtime({ firebase, ...options }: Options) {
  const { secret, webCheckout, mail } = options;
  if (secret.length < 32)
    throw new Error("API_SECRET requires 32 random bytes");
  const clock = options.clock ?? systemClock;
  const { auth, stores } = firebase;
  return {
    origins: options.origins,
    secret,
    clock,
    auth,
    sessions: new AccountSessionsRepository(stores, clock),
    purchases: new PurchasesRepository(stores, clock),
    billing: new BillingRepository(
      stores,
      { webCheckout, notifications: options.paymentNotifications },
      options.prices,
      clock,
    ),
    recovery: new RecoveryRepository(
      stores,
      secret,
      { auth, webCheckout, mail },
      clock,
    ),
    lifecycle: new AccountLifecycleRepository(stores, auth, clock),
  };
}
export type Runtime = ReturnType<typeof runtime>;

export function environment(): Options {
  const env = process.env;
  const local = env.REPASAR_API_EMULATOR === "1";
  if (local && (env.K_SERVICE || env.NODE_ENV === "production"))
    throw new Error("Emulator mode is local only");
  const firebase = local
    ? emulatorClient()
    : projectClient(env.FIREBASE_PROJECT_ID);
  const origins = (env.WEB_ORIGINS ?? "")
    .split(",")
    .filter(Boolean)
    .map((value) => {
      const url = new URL(value);
      if (
        url.origin !== value ||
        !(
          url.protocol === "https:" ||
          (local &&
            url.protocol === "http:" &&
            ["localhost", "127.0.0.1"].includes(url.hostname))
        )
      )
        throw new Error("Invalid WEB_ORIGINS entry");
      return value;
    });
  const result: Options = {
    firebase,
    secret:
      local && !env.API_SECRET
        ? randomBytes(32)
        : Buffer.from(
            z
              .string()
              .regex(/^[a-f0-9]{64}$/i)
              .parse(env.API_SECRET),
            "hex",
          ),
    origins,
  };
  if (env.STRIPE_SECRET_KEY) {
    if (local && !env.STRIPE_SECRET_KEY.startsWith("sk_test_"))
      throw new Error("Use a Stripe test key locally");
    const stripe = stripeClient({
      secretKey: env.STRIPE_SECRET_KEY,
      webhookSecret: env.STRIPE_WEBHOOK_SECRET ?? "",
    });
    result.webCheckout = stripe;
    result.prices = parseWebPrices(env.PREMIUM_OFFERS, local);
    result.paymentNotifications = [stripe];
  }
  if (env.SMTP_URL)
    result.mail = smtpClient({
      url: env.SMTP_URL,
      from: z.email().parse(env.RECOVERY_FROM),
    });
  return result;
}
