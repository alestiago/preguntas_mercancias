import { randomBytes } from "node:crypto";
import {
  emulatorClient,
  projectClient,
  type FirebaseClient,
} from "@repasar/firebase-client";
import {
  AccountLifecycleRepository,
  AccountSessionsRepository,
  OrdersRepository,
  PurchasesRepository,
  RecoveryRepository,
} from "@repasar/user-repositories";
import { createBilling, type Billing } from "./stripe.js";
import { createTransport } from "nodemailer";
import { z } from "zod";

export interface Options {
  firebase: FirebaseClient;
  secret: Buffer;
  origins: string[];
  clock?: () => number;
  billing?: Billing;
  sendCode?: (email: string, code: string) => Promise<void>;
}

// Services reach Firestore only through the repositories, and Firebase Auth through `auth`.
export function runtime({ firebase, ...options }: Options) {
  const { secret } = options;
  if (secret.length < 32)
    throw new Error("API_SECRET requires 32 random bytes");
  const clock = options.clock ?? Date.now;
  const { auth, stores } = firebase;
  return {
    ...options,
    clock,
    auth,
    sessions: new AccountSessionsRepository(stores, clock),
    purchases: new PurchasesRepository(stores, clock),
    orders: new OrdersRepository(stores, clock),
    recovery: new RecoveryRepository(stores, secret, clock),
    lifecycle: new AccountLifecycleRepository(stores, clock),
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
    result.billing = createBilling(env);
  }
  if (env.SMTP_URL) {
    const smtp = createTransport({ url: env.SMTP_URL, requireTLS: true });
    const from = z.email().parse(env.RECOVERY_FROM);
    result.sendCode = async (to, code) => {
      await smtp.sendMail({
        from,
        to,
        subject: "Recupera tu compra en Repasar",
        text: `Tu código de recuperación es ${code}. Caduca en 10 minutos. Si no lo solicitaste, ignora este correo.`,
      });
    };
  }
  return result;
}
