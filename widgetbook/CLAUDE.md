# widgetbook: agent notes

See [README.md](README.md) and [the original plan](../plans/archive/WIDGETBOOK_PLAN.md).

- Use cases mirror source paths from the package name, like Dart tests:
  `packages/ui_kit/lib/src/pill/app_pill.dart` maps to
  `src/ui_kit/lib/src/pill/app_pill.widgetbook.dart`, and
  `packages/quiz_app/lib/src/home/widgets/foo.dart` to
  `src/quiz_app/lib/src/home/widgets/foo.widgetbook.dart`. The folders in
  `src/widgetbook_directories.dart` follow the same path.
  `test/stories_mirror_sources_test.dart` checks this, and that every `ui_kit`
  widget has a story.
- Import real widgets through `package:ui_kit/ui_kit.dart` and
  the `component_library.dart` of `quiz_app` or `pm_app`. Never copy widget code here.
- Callbacks show a SnackBar naming the callback and its value. Reuse the
  helpers in `src/support/`.
- Add knobs only for inputs that change how the widget looks or behaves.
- Widgets that load `pm_app` assets (SVGs, images) need `PmAppAssets`
  (`src/support/pm_app_assets.dart`) around them, or the assets fail to load
  here even though they work in the app.
- Register new use cases in `src/widgetbook_directories.dart`.
  `test/widgetbook_app_test.dart` checks that the catalog builds.

Check: `fvm exec ../tool/verify.sh --only widgetbook`.
