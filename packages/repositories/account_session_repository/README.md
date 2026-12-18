# account_session_repository

An account session is one sign-in of an account on one installation or browser profile. It is unrelated to practice sessions. One `AccountSessionRepository` represents one Firebase UID on this installation. The app supplies device metadata and an account-bound token callback. The [Repasar adapter](../../clients/repasar_client/) handles Connect and the browser manages the HttpOnly cookie. The only persisted device value is a random UUIDv4 in `<keyPrefix>.session_device_key`. Share a single `SharedPreferencesDeviceKey` loader across account changes.

- Use `current()` on resume. It returns null for an absent, expired or different account's session. Transport failures throw `AccountSessionException` and preserve the last known state.
- Call `resumeOrOpen()` when the user intends to sign in. Use `open()` for an explicit new exchange. A server rejection requires recent authentication. Refreshing an old token cannot renew its sign-in time.
- For `AccountSessionLimit`, display the choices and pass the selected object to `replace()`. The server validates the challenge and slot generations. Reopen for new choices if it reports a stale selection.
- `watchSession()` emits the last known session first. `list()` returns all devices with UTC first-use and last-activity times, state and active handles. The API supplies the simultaneous limit. It does not expose a monthly allowance or the start of the latest sign-in.
- Call `recordActivity()` on meaningful interactions. Repeated reports within five minutes are suppressed locally. Neither background timers nor passive reads represent activity.
- Use `revoke(handle)`, `revokeOthers()` or `signOut()`. The BLoC coordinates provider sign-out after closing the server session. Await `close()` before switching accounts. Disposal alone preserves the cookie.

Run `fvm exec ./tool/verify.sh --only account_session_repository` from the repository root.
