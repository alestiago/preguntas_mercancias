# ADR 0006: Design system in ui_kit

- Status: Accepted
- Scope: shared components, theme and Widgetbook
- Date: 2026-12-01 (look and type: 2026-12-04)
- Issue: #8

## Context

A second app will share the look of the first with its own brand. Components in
`pm_app` took strings, icons and label/callback pairs, so each new need added a
parameter, and styling was repeated at call sites.

## Decision

- `packages/ui_kit` holds the theme and the generic components. It depends on
  Flutter and, of the packages in this repository, only on the utility kits
  `dart_kit` and `flutter_kit` (2026-12-09), which know nothing about quizzes
  either. `tool/packages.sh` checks it.
- A component enters when it has two real uses or both apps need it.
- The shared Google and email buttons own their SVGs and appearance. Callers
  supply localized labels and callbacks. Authentication stays in the app.
- Content slots are `Widget`s, including text and icons. A component styles its
  slots with `DefaultTextStyle` and `IconTheme`. The only text parameter is
  `semanticLabel`. Exception (2026-12-05): a component that annotates ranges of
  a text, such as `AppAnnotatedText`, takes that text as a string, because inline
  spans cannot be widget slots. It still inherits the surrounding text style.
- Each component `AppFoo` has an `AppFooStyle` with the properties a caller may
  change. Null properties fall back to defaults derived from the theme.
- `UiKitTheme` provides the brand to everything below it: `UiKitColors` and,
  optionally, a style per component. A component's own `style` wins, then the
  theme's style, then defaults derived from the colors. Brands live in the apps.
- `UiKitApp` is the root of an app, so apps never build a Material theme.
- The public API exposes no Material or Cupertino types. Components may draw with
  Material inside. The Material theme is derived from `UiKitThemeData`, so
  Material widgets that apps still use directly match.
- Each component has a Widgetbook story and a test. Stories and tests mirror the
  source path from the package name, as Dart tests do.
- The look (since the design refresh, 2026-12): mostly white, with one brand
  accent. `UiKitColors.fromAccent` derives every role from it around fixed
  neutrals and status colors. Hairlines separate content; nothing has a
  shadow or an elevation. The ochre `review` role is for marks only (dots,
  bars, icons), because it is below 4.5:1 on white; text uses `reviewText`.
  A test checks the contrast of every text and mark role.
- `ui_kit` bundles Inter (400, 500, 600; SIL Open Font License) and gives its
  text styles as `UiKitTypography`. `UiKitApp` adds the font's license to the
  app's licenses.
- Screens draw buttons, bars, rows, choices, switches and fields with `ui_kit`
  components. The Material theme only styles the few Material widgets left
  (chips, form fields, dialogs, sheets, the drawer, snack bars).

## Alternatives considered

- **String and icon parameters**: fewer characters at call sites, but every
  variation needs a new parameter.
- **Style parameters on the widget**: mixes looks with behavior and cannot be
  passed around or merged.
- **`ThemeData` and theme extensions as the provider**: less code, but every app
  and component would depend on Material's API, and replacing how a component is
  drawn would break callers.

## Consequences

- Call sites choose content; the component keeps it consistent.
- A caller can still pass a styled `Text`, which overrides the slot. Reviewers
  should ask for a style property instead.
- Features read colors and text styles from `UiKitTheme.of(context)`, not
  `Theme.of`. A Material widget that a component replaces should not come
  back into a screen.
- The design refresh added its components (`AppButton` to `AppSheet`) before
  screens used them, as an exception to "two real uses": each had them in the
  approved mocks (plans/DESIGN_REFRESH_PLAN.md).
- `AppAnnotatedText` entered with one use planned (question prompts with
  definitions, plans/SCS_EXPLANATIONS_PLAN.md) and an approved mock, before a
  screen uses it, like the design-refresh components.
- Enforced by `packages/ui_kit/test/conventions_test.dart`,
  `packages/ui_kit/test/src/theme/ui_kit_colors_test.dart` (contrast),
  `widgetbook/test/stories_mirror_sources_test.dart`,
  `widgetbook/test/ui_kit_stories_render_test.dart` and the boundary check in
  `tool/verify.sh`.

## Related code

- [`packages/ui_kit/lib/ui_kit.dart`](../../packages/ui_kit/lib/ui_kit.dart)
- [`packages/ui_kit/CLAUDE.md`](../../packages/ui_kit/CLAUDE.md)
- [`widgetbook/src/ui_kit/`](../../widgetbook/src/ui_kit/)
