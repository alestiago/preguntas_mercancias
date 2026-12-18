import { randomUUID } from "node:crypto";
import { emulatorClient } from "@repasar/firebase-client";
import { SessionDevicesRepository } from "@repasar/user_repositories";

// Make one new, isolated demo account. Never overwrite an existing account or session.
const { auth, sessionDevices } = emulatorClient();
const uid = "demo-" + randomUUID();
const user = await auth.createUser({
  uid,
  displayName: "Alba Demo",
  email: uid + "@example.com",
});
const now = Date.now();
const hour = 3600000;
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
console.log("Demo account created", user.uid);
