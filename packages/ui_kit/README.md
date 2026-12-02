# ui_kit

The design system shared by the quiz apps: theme, layout tokens and generic
components. It depends only on Flutter.

| Component | Use |
| --- | --- |
| `UiKitApp` | Root of an app |
| `UiKitTheme`, `UiKitThemeData`, `UiKitColors` | The brand: colors and component styles |
| `AppLayout`, `AppTypography` | Layout and type tokens |
| `AppConfirmDialog` | Confirm or cancel an action |
| `AppContentFrame` | Center content and limit its width |
| `AppLoadingIndicator` | Centered, indeterminate progress |
| `AppMessagePanel` | Empty and failure states |
| `AppPill` | A short value, such as a score or count |
| `AppStatusBadge` | A tinted circle that shows a status |
| `AppSurface` | A rounded, outlined container |

An app provides its brand once:

```dart
UiKitApp(
  theme: UiKitThemeData(
    colors: UiKitColors.fromSeed(const Color(0xFF136F63)),
    pillStyle: const AppPillStyle(padding: EdgeInsets.all(8)),
  ),
  home: …,
)
```

Components take widgets and style them. One instance can differ through `style`:

```dart
AppPill(
  style: AppPillStyle(backgroundColor: UiKitTheme.of(context).colors.secondaryContainer),
  child: Text('12'),
)
```

Read [CLAUDE.md](CLAUDE.md) before adding a component. Browse them in
[Widgetbook](../../widgetbook/), under `ui_kit`.
