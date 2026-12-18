import type { Account } from "../users/model";

// The URL keeps the selected user, tab and view, so a reload or link restores them.
export function navigate(query: string) {
  if (query === window.location.search) return;
  window.history.pushState(null, "", query || "/");
  window.scrollTo(0, 0);
}

export function openAccount(user: Account) {
  navigate("?" + new URLSearchParams({ user: user.uid }));
}
