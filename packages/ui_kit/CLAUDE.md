# ui_kit: agent notes

The design system shared by the quiz apps. The reasons are in
[ADR 0006](../../docs/decisions/0006-design-system.md). Rules:

- **Generic only.** A component knows nothing about questions, sessions, app
  text, localization or app routes. This package depends on Flutter and, of
  this repository, only on `dart_kit` and `flutter_kit` (such as `ClosedRange`
  for `AppNumberStepperValue`).
- **When to add one**: it has two real uses today, or both apps need it.
  Otherwise keep it in the app.
- **Slots are widgets, even for text.** Take `Widget title`, not `String title`;
  `Widget icon`, not `IconData icon`; `Widget? action`, not a label and a
  callback. The only text a component takes is `semanticLabel`, which is
  read by screen readers and never shown. The exception is a component that
  annotates ranges of its text (`AppAnnotatedText`): it takes `text`, and is listed in
  `_rangeOfTextComponents` of the conventions test.
- **The component styles its slots** with `DefaultTextStyle.merge` and
  `IconTheme.merge`, so callers pass a plain `Text('…')` or `Icon(…)`.
- **No Material types in the public API.** Use `Color`, `TextStyle`, `BorderSide`
  and our own styles, never `ThemeData`, `ColorScheme` or `ButtonStyle`. Import
  Material as `import 'package:flutter/material.dart' as material;` and use it
  only inside method bodies. Code that must not leak goes in `lib/src/internal/`,
  which is never exported.
- **Every component has a style.** `AppFoo` has `final AppFooStyle? style;` and
  a class `AppFooStyle` in the same file, with:
  - nullable properties, for what a caller may change;
  - `static AppFooStyle of(BuildContext)`, the defaults from
    `UiKitTheme.of(context).colors` merged with `fooStyle` of the theme (add that
    property to `UiKitThemeData`);
  - `merge(other)`, which overrides property by property and merges text styles.
  Looks belong in the style. Data, callbacks and layout behavior are widget
  parameters.
- **Every component has a story and a test** at the mirrored path.
- **Type and color come from the theme.** Text styles are
  `UiKitTheme.of(context).typography` (bundled Inter, weights 400–600 only).
  Colors are `UiKitColors` roles: `review` is for marks, so text about review
  uses `reviewText`. `test/src/theme/ui_kit_colors_test.dart` checks contrast.
- **Bundled assets.** Use FlutterGen's `UiKitAssets` from `lib/gen/assets.gen.dart`.
  Add SVGs under `assets/icons/`, run `fvm exec ./tool/regen.sh ui_kit` from
  the repository root and include the generated file with the change.
  `UiKitAssets.icons.email.svg()` already supplies the package name.
- **No shadows, no elevation.** Separate content with hairlines
  (`colors.outline`, `AppLayout.hairline`) and spacing (`AppSpacing`).
- **The Material theme is only for leftovers.** `internal/material_theme.dart`
  styles the Material widgets that screens still use. When a component
  replaces one, delete its theme too.

## Add a component

Paths for a component `AppFoo`:

| What | Path |
| --- | --- |
| Widget and style | `packages/ui_kit/lib/src/foo/app_foo.dart` |
| Export | `packages/ui_kit/lib/ui_kit.dart` |
| Test | `packages/ui_kit/test/src/foo/app_foo_test.dart` |
| Story | `widgetbook/src/ui_kit/lib/src/foo/app_foo.widgetbook.dart` |
| Story registration | `widgetbook/src/widgetbook_directories.dart`, in `ui_kit/lib/src/foo` |

Start from [`app_pill.dart`](lib/src/pill/app_pill.dart), the smallest example.
A story shows the default look and a `Styled` use case with knobs for the style.

`test/conventions_test.dart` and `widgetbook/test/stories_mirror_sources_test.dart`
fail if a path, style or story is missing, if a widget takes text or an icon, or
if Material leaks into the public API.

Check: `fvm exec ../../tool/verify.sh --only ui_kit --only quiz_app --only widgetbook`.
