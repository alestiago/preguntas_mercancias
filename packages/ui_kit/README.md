# ui_kit

The design system shared by the quiz apps: theme, tokens, the Inter font and
generic components. It depends only on Flutter. The look (mostly white, one
brand accent, hairlines instead of shadows) is described in
[plans/DESIGN_REFRESH_PLAN.md](../../plans/DESIGN_REFRESH_PLAN.md) and
[ADR 0006](../../docs/decisions/0006-design-system.md).

| Component | Use |
| --- | --- |
| `UiKitApp` | Root of an app |
| `UiKitTheme`, `UiKitThemeData` | The brand: colors, type and component styles |
| `UiKitColors` | Color roles around one accent, with tested contrast |
| `UiKitTypography` | Text styles, in the bundled Inter |
| `AppLayout`, `AppSpacing` | Radii, sizes and the spacing scale |
| `AppButton` | Primary, secondary, quiet and danger actions |
| `AppTopBar` | The bar at the top of a screen |
| `AppListRow`, `AppListSection` | Rows of a list, grouped under a label |
| `AppChoiceTile` | One choice among several, such as an answer |
| `AppProgressBar` | A bar split into colored segments |
| `AppStepIndicator` | Where the user is in a short sequence |
| `AppStat` | A labeled figure |
| `AppSegmentedControl` | Two to four views of one screen |
| `AppSwitch`, `AppTextField`, `AppNumberStepper` | Form controls |
| `AppSheet` | Content of a bottom sheet |
| `AppConfirmDialog` | Confirm or cancel an action |
| `AppBanner` | A status that appears after something happens |
| `AppContentFrame` | Center content and limit its width |
| `AppLoadingIndicator` | Centered, indeterminate progress |
| `AppMessagePanel` | Empty and failure states, with an icon or an illustration |
| `AppPill` | A short value, such as a score or count |
| `AppStatusBadge` | A small filled circle that shows a status |
| `AppSurface` | A rounded, outlined container |

An app provides its brand once:

```dart
UiKitApp(
  theme: UiKitThemeData(
    colors: UiKitColors.fromAccent(const Color(0xFF136F63)),
    pillStyle: const AppPillStyle(padding: EdgeInsets.all(8)),
  ),
  home: …,
)
```

Components take widgets and style them. One instance can differ through `style`:

```dart
AppPill(
  style: AppPillStyle(backgroundColor: UiKitTheme.of(context).colors.surfaceMuted),
  child: Text('12'),
)
```

Read [CLAUDE.md](CLAUDE.md) before adding a component. Browse them in
[Widgetbook](../../widgetbook/), under `ui_kit`.
