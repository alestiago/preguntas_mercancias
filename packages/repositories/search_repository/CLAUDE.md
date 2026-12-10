# search_repository: agent notes

- **Repository layer** (ADR 0011): no other repository among its
  dependencies, and no Flutter imports in the code. It is a Flutter package
  only because `quiz_search` opens its index with `drift_flutter`.
- **Index before searching**: every search method makes its index match the
  content first. Keep it here, not in the BLoCs.
- **The indexes are derived data** (ADR 0004's exception): never user data.
- Tests build it over fake indexes; it needs no fake of its own.

Check: `fvm exec ../../../tool/verify.sh --only search_repository` (flutter analyze --no-pub, flutter test --no-pub).
