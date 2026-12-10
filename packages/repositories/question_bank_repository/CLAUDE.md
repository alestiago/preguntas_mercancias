# question_bank_repository: agent notes

- **Repository layer** (ADR 0011): no Flutter, and no other repository among
  its dependencies. Work that needs another repository, such as indexing the
  bank for search, belongs to a BLoC (`HomeBloc`).
- **Load once, retry a failure**: `loadCatalog` shares a successful load and
  forgets a failed one (`cacheSuccessfulFuture` of `dart_kit`). Keep both.
- **The glossary never fails a catalog load**: it stays empty, and the next
  catalog load tries it again.
- Tests build it over fake load functions; it needs no fake of its own.

Check: `fvm exec ../../../tool/verify.sh --only question_bank_repository` (dart analyze, dart test).
