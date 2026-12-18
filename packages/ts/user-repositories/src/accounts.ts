export type AccountKind = "google" | "email" | "guest";

/** The fields of a Firebase Auth user that decide its kind. */
export type AccountIdentity = {
  email?: string;
  phoneNumber?: string;
  providerData: readonly { providerId: string }[];
};

/**
 * A guest has no linked provider, email or phone. Receipt recovery relies on
 * this, so any linked identity, even one the apps don't offer, is not a guest.
 */
export function accountKind(user: AccountIdentity): AccountKind {
  if (
    user.providerData.some((provider) => provider.providerId === "google.com")
  )
    return "google";
  if (user.providerData.length > 0 || user.email || user.phoneNumber)
    return "email";
  return "guest";
}
