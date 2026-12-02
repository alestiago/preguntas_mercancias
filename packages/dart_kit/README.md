# dart_kit

Generic pure Dart utilities, shared by the packages of this repository. It knows
nothing about quizzes and depends on no package of this repository, so any
package may use it, including pure Dart ones.

| Utility | What it does |
| --- | --- |
| `AsyncState<T>` | A value that is loading (`AsyncLoading`), loaded (`AsyncData`) or failed (`AsyncFailure`) |
| `cacheSuccessfulFuture` | Shares a running load and reuses its first success; a failure is forgotten so the caller can retry |
| `LoadGeneration` | Tells a finished load whether a newer one replaced it, so stale results are dropped |

Flutter utilities go in [`flutter_kit`](../flutter_kit/), and test helpers in
[`flutter_test_kit`](../flutter_test_kit/).
