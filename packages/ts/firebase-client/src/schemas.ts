import { Timestamp } from "firebase-admin/firestore";
import { z } from "zod";
import { sessionLimit } from "./limits.ts";

// Validate before passing a segment to Firestore, which also accepts nested paths.
const segment = z
  .string()
  .min(1)
  .max(128)
  .regex(/^[^/]+$/u)
  .refine(
    (value) => value !== "." && value !== ".." && !/^__.*__$/su.test(value),
  );
export const uidSchema = segment;
export const deviceKeySchema = segment;
const timestamp = z.instanceof(Timestamp);

export const deviceInfoSchema = z.strictObject({
  name: z.string().trim().min(1).max(128),
  kind: z.enum(["laptop", "phone", "tablet", "desktop"]),
  platform: z.string().trim().min(1).max(128),
});

export const deviceSchema = deviceInfoSchema
  .extend({
    firstSeenAt: timestamp,
    lastActiveAt: timestamp,
    endedAt: timestamp.optional(),
    endedBy: z.enum(["closed", "revoked"]).nullable(),
  })
  .refine(
    (value) => value.firstSeenAt.toMillis() <= value.lastActiveAt.toMillis(),
    {
      message: "Last activity must follow first use",
    },
  );

export const sessionSchema = z.strictObject({
  deviceKey: deviceKeySchema,
  // A generation identifier, never a bearer token.
  id: z.uuid(),
  expiresAt: timestamp,
  credentialHash: z
    .string()
    .regex(/^[a-f0-9]{64}$/)
    .optional(),
  authenticatedAt: timestamp.optional(),
});

export const slotsSchema = z.strictObject({
  sessions: z
    .array(sessionSchema)
    .max(sessionLimit)
    .refine(
      (values) =>
        new Set(values.map((value) => value.deviceKey)).size ===
          values.length &&
        new Set(values.map((value) => value.id)).size === values.length,
      "Duplicate session or device",
    ),
});

export type DeviceInfo = z.infer<typeof deviceInfoSchema>;
export type DeviceDocument = z.infer<typeof deviceSchema>;
export type Session = z.infer<typeof sessionSchema>;
