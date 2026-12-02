# flutter_test_kit: agent notes

- **Generic only**: no quiz types and no package of this repository (the
  boundary check in `tool/verify.sh` enforces it). Quiz helpers go in
  `quiz_app_test`.
- **Screenshots never run in the gate**: `screenshotTest` is skipped unless
  `tool/screenshots.sh` sets `SCREENSHOT_DIRECTORY`.

Check: `fvm exec ../../tool/verify.sh --only flutter_test_kit`.
