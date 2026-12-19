import type { IncomingHttpHeaders } from "node:http";
import Stripe from "stripe";
import type {
  Checkout,
  CheckoutRequest,
  PaidCheckout,
  PaymentEvent,
  PaymentNotifications,
  WebCheckout,
} from "@repasar/user-repositories";

export interface StripeSettings {
  webhookSecret: string;
  /** Whether the key is a live one. Events from the other mode are refused. */
  live: boolean;
}

/** Stripe for a secret key (`sk_live_…` or `sk_test_…`) and its webhook signing secret (`whsec_…`). */
export function stripeClient({
  secretKey,
  webhookSecret,
}: {
  secretKey: string;
  webhookSecret: string;
}) {
  if (!/^sk_(live|test)_/.test(secretKey))
    throw new Error("Expected a Stripe secret key");
  if (!webhookSecret.startsWith("whsec_"))
    throw new Error("Expected a Stripe webhook secret");
  return new StripeClient(new Stripe(secretKey), {
    webhookSecret,
    live: secretKey.startsWith("sk_live_"),
  });
}

/**
 * Web purchases through Stripe Checkout, settled by Stripe webhooks. The only
 * code that imports the Stripe SDK: it translates between Stripe and our terms
 * and decides nothing else.
 */
export class StripeClient implements WebCheckout, PaymentNotifications {
  readonly provider = "stripe" as const;
  private readonly stripe: Stripe;
  private readonly settings: StripeSettings;

  constructor(stripe: Stripe, settings: StripeSettings) {
    this.stripe = stripe;
    this.settings = settings;
  }

  async open(request: CheckoutRequest): Promise<Checkout | null> {
    const session = request.checkoutRef
      ? await this.stripe.checkout.sessions.retrieve(request.checkoutRef)
      : await this.createSession(request);
    if (!session.url || session.status !== "open") return null;
    return { ref: session.id, url: session.url };
  }

  async findPaid(email: string, bankId: string) {
    const sessions = await this.stripe.checkout.sessions.list({
      status: "complete",
      customer_details: { email },
      limit: 100,
    });
    const paid: PaidCheckout[] = [];
    for (const session of sessions.data) {
      const receipt = session.customer_details?.email;
      if (
        receipt &&
        receipt.toLowerCase() === email.toLowerCase() &&
        session.payment_status === "paid" &&
        session.metadata?.bankId === bankId
      )
        paid.push({ checkoutRef: session.id, receipt });
    }
    return paid;
  }

  verify(body: Buffer, headers: IncomingHttpHeaders) {
    // Signature verification requires the original bytes, including whitespace.
    const signature = headers["stripe-signature"];
    if (typeof signature !== "string") return null;
    let event: Stripe.Event;
    try {
      event = this.stripe.webhooks.constructEvent(
        body,
        signature,
        this.settings.webhookSecret,
      );
    } catch {
      return null;
    }
    // A test event never grants Premium in live mode, nor the reverse.
    if (event.livemode !== this.settings.live) return null;
    return read(event);
  }

  private createSession(request: CheckoutRequest) {
    const metadata = {
      orderId: request.orderId,
      bankId: request.bankId,
      productId: request.productId,
    };
    return this.stripe.checkout.sessions.create(
      {
        mode: "payment",
        client_reference_id: request.orderId,
        metadata,
        payment_intent_data: { metadata },
        line_items: [
          {
            quantity: 1,
            price_data: {
              currency: request.currency.toLowerCase(),
              unit_amount: request.amountMinor,
              product_data: { name: request.name },
            },
          },
        ],
        success_url: request.successUrl,
        cancel_url: request.cancelUrl,
      },
      { idempotencyKey: request.orderId },
    );
  }
}

const ignored: PaymentEvent = { type: "ignored" };

function read(event: Stripe.Event): PaymentEvent {
  const at = event.created * 1000;
  switch (event.type) {
    case "checkout.session.completed":
    case "checkout.session.async_payment_succeeded":
      return paid(event.data.object, at);
    case "charge.refunded":
      return refunded(event.data.object, at);
    default:
      return ignored;
  }
}

function paid(session: Stripe.Checkout.Session, paidAt: number): PaymentEvent {
  if (session.mode !== "payment" || session.payment_status !== "paid")
    return ignored;
  const { metadata } = session;
  const paymentRef = idOf(session.payment_intent);
  if (
    !metadata?.orderId ||
    metadata.orderId !== session.client_reference_id ||
    metadata.productId !== "premium" ||
    !metadata.bankId ||
    !paymentRef ||
    !session.currency ||
    session.amount_total === null
  )
    throw new Error("Missing checkout details");
  return {
    type: "paid",
    settlement: {
      checkoutRef: session.id,
      orderId: metadata.orderId,
      paymentRef,
      bankId: metadata.bankId,
      productId: "premium",
      currency: session.currency.toUpperCase(),
      amountMinor: session.amount_total,
      paidAt,
    },
  };
}

function refunded(charge: Stripe.Charge, refundedAt: number): PaymentEvent {
  // A partial refund keeps the grant, and a charge outside Checkout has no order.
  if (
    !charge.refunded ||
    charge.amount_refunded !== charge.amount ||
    !charge.metadata?.orderId
  )
    return ignored;
  const paymentRef = idOf(charge.payment_intent);
  if (!paymentRef) throw new Error("Missing payment reference");
  return {
    type: "refunded",
    payment: { provider: "stripe", paymentRef },
    refundedAt,
  };
}

function idOf(intent: string | Stripe.PaymentIntent | null) {
  return typeof intent === "string" ? intent : intent?.id;
}
