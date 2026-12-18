import type { HandlerContext } from "@connectrpc/connect";

const name = "__Host-repasar";
const flags = "Path=/; Secure; HttpOnly; SameSite=Lax";

/**
 * The cookie carries `base64url(uid).bankId.secret`. Only the secret's hash is
 * stored. A client holds one session, for the product it opened.
 */
export function setSessionCookie(
  context: HandlerContext,
  value: string,
  maxAgeSeconds: number,
) {
  context.responseHeader.set(
    "set-cookie",
    `${name}=${value}; ${flags}; Max-Age=${maxAgeSeconds}`,
  );
}

export function clearSessionCookie(context: HandlerContext) {
  context.responseHeader.set("set-cookie", `${name}=; ${flags}; Max-Age=0`);
}

export function readSessionCookie(headers: Headers) {
  return headers
    .get("cookie")
    ?.split(/;\s*/)
    .find((value) => value.startsWith(name + "="))
    ?.slice(name.length + 1);
}
