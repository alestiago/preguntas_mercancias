# firebase_authentication_client: agent notes

- Keep Firebase and Google SDK types in this adapter. Features receive the
  pure Dart repository. See [README.md](README.md) and ADR 0011.
- With no project configured, skip SDK startup. Use FlutterFire-generated
  options for each environment. Never log tokens, links or SDK errors.
- Use `userChanges()` for the initial identity and profile changes. Let the
  repository filter duplicates. Only use the native Google plugin off web.
- Inject fake SDKs for tests. Keep live project settings out of fixtures.

Check: `fvm exec ../../../tool/verify.sh --only firebase_authentication_client` (flutter analyze --no-pub, flutter test --no-pub).
