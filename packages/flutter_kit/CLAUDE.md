# flutter_kit: agent notes

- **Generic only**: no quiz types and no package of this repository (the
  boundary check in `tool/verify.sh` enforces it).
- **Not for widgets**: a reusable widget is a component and goes in `ui_kit`,
  with a style and a story (ADR 0006). This package holds helpers such as
  `BuildContext` extensions.
- **Pure Dart helpers go in `dart_kit`**, so pure Dart packages can use them.
- **When to add something**: it has two real uses today.
- **Markdown comes from here**: `flutter_kit` re-exports `flutter_markdown_plus`
  and is the only package that depends on it (`tool/verify.sh` checks). Other
  packages import `package:flutter_kit/flutter_kit.dart` to get `MarkdownBody`
  and `MarkdownStyleSheet`.

Check: `fvm exec ../../tool/verify.sh --only flutter_kit` (flutter analyze, flutter test).
