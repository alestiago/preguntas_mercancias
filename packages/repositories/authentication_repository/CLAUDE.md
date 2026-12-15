# authentication_repository: agent notes

- Keep this package pure Dart. Implement `AuthenticationClient` in a separate
  provider package. Keep provider objects and exceptions inside that adapter.
- The client owns the current identity. A successful command alone never
  changes what `watchUser()` emits. Every listener needs the current value first.
- Keep credentials out of user models, errors and logs. Read tokens on demand.
- Test the real repository over a fake client, following ADR 0011.

Check: `fvm exec ../../../tool/verify.sh --only authentication_repository` (dart analyze, dart test).
