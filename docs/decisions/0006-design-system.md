# ADR 0006: Design system in ui_kit

- Status: Accepted
- Scope: shared components, theme and Widgetbook
- Date: 2026-12-01
- Issue: #8

## Context

A second app will share the look of the first with its own brand. Components in
`pm_app` took strings, icons and label/callback pairs, so each new need added a
parameter, and styling was repeated at call sites.

## Decision

- `packages/ui_kit` holds the theme and the generic components. It depends on
  Flutter and on no other package in this repository.
- A component enters when it has two real uses or both apps need it.
- Content slots are `Widget`s, including text and icons. A component styles its
  slots with `DefaultTextStyle` and `IconTheme`. The only text parameter is
  `semanticLabel`.
- Each component `AppFoo` has an `AppFooStyle` with the properties a caller may
  change. Null properties fall back to defaults derived from the theme.
- `AppTheme.light` takes the seed color. Brand colors live in the apps.
- Each component has a Widgetbook story and a test. Stories and tests mirror the
  source path from the package name, as Dart tests do.

## Alternatives considered

- **String and icon parameters**: fewer characters at call sites, but every
  variation needs a new parameter.
- **Style parameters on the widget**: mixes looks with behavior and cannot be
  passed around or merged.
- **Styles as theme extensions**: would allow app-wide overrides. Not needed
  yet, since defaults already follow the theme. It can be added to `defaultsOf`
  without changing callers.

## Consequences

- Call sites choose content; the component keeps it consistent.
- A caller can still pass a styled `Text`, which overrides the slot. Reviewers
  should ask for a style property instead.
- Enforced by `packages/ui_kit/test/conventions_test.dart`,
  `widgetbook/test/stories_mirror_sources_test.dart`,
  `widgetbook/test/ui_kit_stories_render_test.dart` and the boundary check in
  `tool/verify.sh`.

## Related code

- [`packages/ui_kit/lib/ui_kit.dart`](../../packages/ui_kit/lib/ui_kit.dart)
- [`packages/ui_kit/CLAUDE.md`](../../packages/ui_kit/CLAUDE.md)
- [`widgetbook/src/ui_kit/`](../../widgetbook/src/ui_kit/)
