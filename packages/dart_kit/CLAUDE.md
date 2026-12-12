# dart_kit: agent notes

- **Generic only**: no quiz types and no package of this repository (the
  boundary check in `tool/verify.sh` enforces it). No Flutter imports either:
  Flutter helpers go in `flutter_kit`, test helpers in `flutter_test_kit`.
- **When to add something**: it has two real uses today, or it replaces code
  that is generic but was written inside a feature. One use stays where it is.
- **`AsyncState` is for states with loading, data and failure**. An empty
  result is data (an empty list), not a fourth case. A state with fields every
  case shares, or with more cases, keeps its own sealed class (see
  `PracticeState`, `SettingsState`).
- **`ClosedRange`** is the numbers from `min` to `max`, both included, with
  `contains` and `clamp`. It is generic over `num`, and `const`.
- **`ListPage`** is the first items of a list and whether more follow. Stores
  return it for bounded, newest-first lists.
- **`SegmentedText`** is a string with ordered, non-overlapping `StringRange`s
  (such as the words a search matched), cut into `segments` to draw it. A
  range counts UTF-16 code units, as `String.substring` does.
- **Stream operators come from `rxdart`, re-exported here** (`Rx.combineLatest2`,
  `switchMap`, ...). Don't write one of your own, and don't depend on `rxdart`
  directly: import `dart_kit`. Keep `WatchedValue` for watched values; a
  `BehaviorSubject` doesn't replay its value to a watch started after close.
- **`WatchedValue`** is a value whose watchers get it at once, then every
  change. Use it instead of a broadcast controller plus a replayed value.

Check: `fvm exec ../../tool/verify.sh --only dart_kit` (dart analyze, dart test).
