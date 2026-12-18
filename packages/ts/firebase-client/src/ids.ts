import { z } from "zod";

// Validate before passing a segment to Firestore, which also accepts nested paths.
export const documentIdSchema = z
  .string()
  .min(1)
  .max(128)
  .regex(/^[^/]+$/u)
  .refine(
    (value) => value !== "." && value !== ".." && !/^__.*__$/su.test(value),
  );
export const uidSchema = documentIdSchema;

export const bankIdSchema = z
  .string()
  .min(1)
  .max(128)
  .regex(/^[a-z0-9_-]+$/);

// Provider references (payments, Checkout Sessions) are printable ASCII.
export const referenceSchema = z
  .string()
  .min(1)
  .max(512)
  .regex(/^[!-~]+$/);

export const sha256HexSchema = z.string().regex(/^[a-f0-9]{64}$/);
export const purchaseIdSchema = sha256HexSchema;
