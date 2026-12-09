# flutter_kit

Generic Flutter utilities that are not widgets. It knows nothing about quizzes
or the design system and depends on no package of this repository.

| Utility | What it does |
| --- | --- |
| `context.prefersLargeText` | Whether the text scale is above `largeTextScale` (1.3), so a layout should make room |
| `Localized<T>` | A value read from the app's localizations: `T Function(BuildContext)`, such as an ARB string in a configuration |
| `MarkdownBody`, `MarkdownStyleSheet`, ... | Re-exported from [`flutter_markdown_plus`](https://pub.dev/packages/flutter_markdown_plus). This package is its only entry point: others render markdown through `flutter_kit` and never depend on it directly |

Components go in [`ui_kit`](../ui_kit/), pure Dart utilities in
[`dart_kit`](../dart_kit/), and test helpers in
[`flutter_test_kit`](../flutter_test_kit/).
