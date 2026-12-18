import { randomBytes, randomUUID } from "node:crypto";
import { emulatorClient } from "@repasar/firebase-client";
import {
  OrdersRepository,
  PurchasesRepository,
  RecoveryRepository,
  SessionDevicesRepository,
} from "@repasar/user_repositories";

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

const { auth, sessionDevices, billing, purchases } = emulatorClient();
const now = Date.now();
const hour = 3600000;
const day = 24 * hour;

async function createUser(label?: string) {
  const uid = "demo-" + randomUUID();
  await auth.createUser(
    label ? { uid, displayName: label, email: uid + "@example.com" } : { uid },
  );
  return uid;
}

async function seedDevices(uid: string) {
  let time = now - 48 * hour;
  const repository = new SessionDevicesRepository(sessionDevices, () => time);
  const tablet = await repository.open(
    uid,
    "tablet",
    { name: "iPad", kind: "tablet", platform: "Safari · iPadOS" },
    now + hour,
  );
  if (tablet.status !== "opened")
    throw new Error("Expected a new tablet session");
  await repository.end(uid, tablet.session.id, "closed");
  time = now - 3 * hour;
  await repository.open(
    uid,
    "phone",
    { name: "Pixel", kind: "phone", platform: "Chrome · Android" },
    now + 24 * hour,
  );
  time = now - hour;
  const laptop = await repository.open(
    uid,
    "laptop",
    { name: "MacBook", kind: "laptop", platform: "Chrome · macOS" },
    now + 24 * hour,
  );
  if (laptop.status !== "opened")
    throw new Error("Expected a new laptop session");
  time = now;
  await repository.recordActivity(uid, laptop.session.id);
}

async function seedPurchase(uid: string, scenario: string) {
  const paidAt = now - (scenario === "expired-premium" ? 370 : 7) * day;
  const orders = new OrdersRepository(billing, () => paidAt);
  const id = randomUUID();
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
    await new PurchasesRepository(purchases).recordFullRefund(
      { provider: "stripe", paymentRef },
      now - day,
    );
  }
  if (scenario === "recovery") {
    const targetUid = await createUser();
    const recovery = new RecoveryRepository(billing, randomBytes(32));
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
