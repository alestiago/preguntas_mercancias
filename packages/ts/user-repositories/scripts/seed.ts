// Sample accounts for the local emulators, written through the repositories.
import { randomBytes, randomUUID } from "node:crypto";
import { emulatorClient, orderId } from "@repasar/firebase-client";
import { day, hour } from "@repasar/ts-kit";
import {
  AccountSessionsRepository,
  OrdersRepository,
  PurchasesRepository,
  RecoveryCodesRepository,
} from "../src/index.ts";

const scenarios = [
  "device-limit",
  "active-premium",
  "expired-premium",
  "refunded-purchase",
  "recovery",
];
const args = process.argv.slice(2);
const scenario = args.length === 0 ? "device-limit" : args[1];
if (
  args.length &&
  (args.length !== 2 ||
    args[0] !== "--scenario" ||
    ![...scenarios, "all"].includes(scenario))
) {
  throw new Error(
    "Usage: seed:emulator --scenario " + [...scenarios, "all"].join("|"),
  );
}

const { auth, stores } = emulatorClient();
const now = Date.now();

async function createUser(label?: string) {
  const uid = "demo-" + randomUUID();
  await auth.createUser(
    label ? { uid, displayName: label, email: uid + "@example.com" } : { uid },
  );
  return uid;
}

// Two Mercancías sessions at the limit, one closed, and an Enfermería session
// on the same phone, which has its own limit.
async function seedDevices(uid: string) {
  let time = now - 48 * hour;
  const repository = new AccountSessionsRepository(stores, () => time);
  const bankId = "mercancias";
  const tablet = await repository.open({
    uid,
    bankId,
    deviceKey: "tablet",
    device: { name: "iPad", kind: "tablet", platform: "Safari · iPadOS" },
    expiresAt: now + hour,
  });
  if (tablet.status !== "opened")
    throw new Error("Expected a new tablet session");
  await repository.end(uid, bankId, tablet.session.id, "closed");
  time = now - 3 * hour;
  await repository.open({
    uid,
    bankId,
    deviceKey: "phone",
    device: { name: "Pixel", kind: "phone", platform: "Chrome · Android" },
    expiresAt: now + 24 * hour,
  });
  time = now - hour;
  const laptop = await repository.open({
    uid,
    bankId,
    deviceKey: "laptop",
    device: { name: "MacBook", kind: "laptop", platform: "Chrome · macOS" },
    expiresAt: now + 24 * hour,
  });
  if (laptop.status !== "opened")
    throw new Error("Expected a new laptop session");
  await repository.open({
    uid,
    bankId: "scs_enfermero",
    deviceKey: "phone-scs_enfermero",
    device: { name: "Pixel", kind: "phone", platform: "Chrome · Android" },
    expiresAt: now + 24 * hour,
  });
  time = now;
  await repository.recordActivity(uid, bankId, laptop.session.id);
}

async function seedPurchase(uid: string, scenario: string) {
  const paidAt = now - (scenario === "expired-premium" ? 370 : 7) * day;
  const orders = new OrdersRepository(stores, () => paidAt);
  const id = orderId({ uid, requestId: randomUUID() });
  const checkoutRef = "cs_demo_" + id;
  const paymentRef = "pi_demo_" + id;
  const product = {
    bankId: "mercancias",
    productId: "premium",
    amountMinor: 999,
    currency: "EUR",
  } as const;
  await orders.create({ id, uid, ...product });
  await orders.attachCheckout(id, checkoutRef);
  const { purchaseId } = await orders.fulfill({
    orderId: id,
    checkoutRef,
    paymentRef,
    paidAt,
    ...product,
  });
  if (scenario === "refunded-purchase") {
    await new PurchasesRepository(stores).recordFullRefund(
      { provider: "stripe", paymentRef },
      now - day,
    );
  }
  if (scenario === "recovery") {
    const targetUid = await createUser();
    const recovery = new RecoveryCodesRepository(stores, randomBytes(32));
    const request = {
      purchaseId,
      requestId: randomUUID(),
      ownerUid: uid,
      targetUid,
    };
    const code = await recovery.issue(request);
    if (!code || (await recovery.confirm(request, code)) !== "recovered")
      throw new Error("Demo recovery failed");
    console.log("Recovered by guest", targetUid);
  }
  console.log("Purchase", purchaseId);
}

for (const name of scenario === "all" ? scenarios : [scenario]) {
  const uid = await createUser(
    name === "recovery"
      ? undefined
      : name === "device-limit"
        ? "Alba Demo"
        : "Demo " + name,
  );
  console.log(name, uid);
  if (name === "device-limit") await seedDevices(uid);
  else await seedPurchase(uid, name);
}
