import type { Account, Device } from "./model";

const minute = 60_000;
const day = 1440 * minute;

// TODO(firebase): Replace these fixtures with paginated Firebase Auth lookups
// and per-account Firestore device history. Keep Admin SDK access on the server.
export function fakeDirectory(now: number): Account[] {
  const hardware = {
    mac: ["MacBook Pro", "laptop", "Chrome · macOS"],
    iphone: ["iPhone 15 Pro", "phone", "Safari · iOS"],
    tablet: ["iPad Air", "tablet", "Safari · iPadOS"],
    pc: ["PC Windows", "desktop", "Edge · Windows 11"],
    android: ["Samsung Galaxy S24", "phone", "Chrome · Android"],
    laptop: ["Lenovo ThinkPad", "laptop", "Firefox · Windows 11"],
  } as const;

  function device(
    model: keyof typeof hardware,
    minutesAgo: number,
    session: Device["session"] = "active",
  ): Device {
    const [name, kind, platform] = hardware[model];
    return {
      key: `demo-${model}-${minutesAgo}`,
      name,
      kind,
      platform,
      session,
      firstSeen: now - minutesAgo * minute - 25 * day,
      lastActive: now - minutesAgo * minute,
    };
  }

  function account(
    uid: string,
    name: string,
    email: string | null,
    method: Account["method"],
    devices: Device[],
  ): Account {
    return {
      uid,
      name,
      email: email && email + "@example.com",
      method,
      created: now - (120 + name.length * 3) * day,
      devices,
    };
  }

  return [
    account("k8Tf3mQ2xRp7Lv9a", "Lucía Martín", "lucia.martin", "Google", [
      device("mac", 2),
      device("iphone", 180),
      device("tablet", 4320, "closed"),
      device("pc", 17280, "revoked"),
    ]),
    account("f7Yq5jNm2hGc6aRt", "Carlos Ruiz", "carlos.ruiz", "Correo", [
      device("android", 6),
      device("laptop", 3900, "expired"),
    ]),
    account("x4Mr7Qs0pKm5eNh1", "Sofía García", "sofia.garcia", "Google", [
      device("iphone", 18),
      device("mac", 70),
    ]),
    account("a2Ls3rB0pCk6jTf7", "Daniel López", "daniel.lopez", "Google", [
      device("laptop", 44),
    ]),
    account("d4Jm9aT8qWp5eGc7", "Elena Navarro", "elena.navarro", "Correo", [
      device("tablet", 62),
      device("mac", 2820, "closed"),
    ]),
    account("g5Tr7pV6xMh2lQw9", "Pablo Torres", "pablo.torres", "Google", [
      device("pc", 130),
      device("android", 350),
    ]),
    account("z3Js5dW7tBe9vPr2", "Marta Sánchez", "marta.sanchez", "Correo", [
      device("iphone", 310, "closed"),
    ]),
    account("n6Ea5sH7pMo4kQl0", "Adrián Díaz", "adrian.diaz", "Google", [
      device("mac", 1280),
    ]),
    account("v9Tc7mN3xWp0fQr6", "Claudia Reyes", "claudia.reyes", "Correo", [
      device("android", 2880),
    ]),
    account("h4Jo2lD9pGh3eAw4", "Invitado", null, "Invitado", [
      device("tablet", 5760),
    ]),
    account("r2Km6pV1qNs8tYj9", "Nuria Gil", "nuria.gil", "Google", [
      device("pc", 34560, "expired"),
    ]),
    account("w1Kg0mZ8fBc2oQp9", "Hugo Ortega", "hugo.ortega", "Correo", []),
  ];
}
