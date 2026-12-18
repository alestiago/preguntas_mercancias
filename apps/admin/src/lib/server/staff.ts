import { OAuth2Client } from "google-auth-library";

const issuer = "https://cloud.google.com/iap";
const cloudRunAudience =
  /^\/projects\/\d+\/locations\/[a-z0-9-]+\/services\/[a-z0-9-]+$/;
const client = new OAuth2Client();

/** Who is signed in. Where the data comes from is a separate choice (see `environment.ts`). */
export type Staff = {
  email: string;
  subject: string;
  provider: "iap" | "local";
};

async function iapKeys() {
  return (await client.getIapPublicKeys()).pubkeys;
}

// Pass only request-specific assertions. Never trust the unsigned email header.
export async function authenticateStaff(
  env: NodeJS.ProcessEnv,
  assertion: string | null,
  keys: typeof iapKeys = iapKeys,
): Promise<Staff | null> {
  const mode = env.REPASAR_ADMIN_MODE;
  if (mode === "fake") {
    if (env.NODE_ENV !== "development" || env.K_SERVICE || env.K_REVISION)
      return null;
    return {
      email: "admin@example.com",
      subject: "local-admin",
      provider: "local",
    };
  }

  const audience = env.IAP_AUDIENCE;
  if (
    mode !== "real" ||
    !audience ||
    !cloudRunAudience.test(audience) ||
    !assertion
  )
    return null;

  try {
    const header = JSON.parse(
      Buffer.from(assertion.split(".")[0], "base64url").toString("utf8"),
    );
    if (header.alg !== "ES256" || typeof header.kid !== "string" || !header.kid)
      return null;
    const ticket = await client.verifySignedJwtWithCertsAsync(
      assertion,
      await keys(),
      audience,
      [issuer],
    );
    const claims = ticket.getPayload();
    const now = Math.floor(Date.now() / 1000);
    // IAP issues short-lived assertions. Apply tighter time bounds than the library's OAuth defaults.
    if (
      !claims ||
      typeof claims.email !== "string" ||
      !claims.email.trim() ||
      typeof claims.sub !== "string" ||
      !claims.sub.trim() ||
      !Number.isInteger(claims.iat) ||
      !Number.isInteger(claims.exp) ||
      claims.iat > now + 30 ||
      claims.exp <= now ||
      claims.exp <= claims.iat ||
      claims.exp - claims.iat > 660
    )
      return null;
    return { email: claims.email, subject: claims.sub, provider: "iap" };
  } catch {
    // Google verification errors can include the entire JWT.
    return null;
  }
}
