# flutter_kit

Generic Flutter utilities that are not widgets. It knows nothing about quizzes
or the design system and depends on no package of this repository.

| Utility | What it does |
| --- | --- |
| `context.prefersLargeText` | Whether the text scale is above `largeTextScale` (1.3), so a layout should make room |

Components go in [`ui_kit`](../ui_kit/), pure Dart utilities in
[`dart_kit`](../dart_kit/), and test helpers in
[`flutter_test_kit`](../flutter_test_kit/).
