# ui_kit

The design system shared by the quiz apps: theme, layout tokens and generic
components. It depends only on Flutter.

| Component | Use |
| --- | --- |
| `AppTheme`, `AppLayout`, `AppTypography`, `AppResultColors` | Theme from a brand color, and tokens |
| `AppConfirmDialog` | Confirm or cancel an action |
| `AppContentFrame` | Center content and limit its width |
| `AppLoadingIndicator` | Centered, indeterminate progress |
| `AppMessagePanel` | Empty and failure states |
| `AppPill` | A short value, such as a score or count |
| `AppStatusBadge` | A tinted circle that shows a status |
| `AppSurface` | A rounded, outlined container |

Components take widgets and style them; looks are changed through `style`:

```dart
AppPill(
  style: AppPillStyle(backgroundColor: colorScheme.secondaryContainer),
  child: Text('12'),
)
```

Read [CLAUDE.md](CLAUDE.md) before adding a component. Browse them in
[Widgetbook](../../widgetbook/), under `ui_kit`.
