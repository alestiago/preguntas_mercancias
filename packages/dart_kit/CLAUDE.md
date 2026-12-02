# dart_kit: agent notes

- **Generic only**: no quiz types and no package of this repository (the
  boundary check in `tool/verify.sh` enforces it). No Flutter imports either:
  Flutter helpers go in `flutter_kit`, test helpers in `flutter_test_kit`.
- **When to add something**: it has two real uses today, or it replaces code
  that is generic but was written inside a feature. One use stays where it is.
- **`AsyncState` is for exactly three cases** (loading, data, failure). A state
  with an empty case, or with fields every case shares, keeps its own sealed
  class (see `AnswerHistoryState`, `PracticeState`).

Check: `fvm exec ../../tool/verify.sh --only dart_kit` (dart analyze, dart test).
