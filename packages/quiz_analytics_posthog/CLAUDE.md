# quiz_analytics_posthog: agent notes

See [README.md](README.md). Rules agents most often get wrong:

- **Only apps depend on this package.** Features and other `quiz_*` packages
  depend on `quiz_analytics` and receive an `Analytics`; they never import
  PostHog. Tests and screenshots use `NoopAnalytics` or a fake.
- **Nothing beyond the catalog.** Don't turn on autocapture, lifecycle events,
  session replay, surveys, feature flags, GeoIP or person profiles, and never
  call `identify`: events are anonymous and `quiz_analytics`' catalog is the
  whole list of what is collected. `post_hog_analytics_test.dart` pins the
  configuration. Changing it is a privacy decision: record it in an ADR and
  update the privacy policy.
- **It starts opted out.** Only `setEnabled(true)`, following the user's
  choice, starts sending. Don't make a project or a build send by default.
- **The `app` values (`preguntas_mercancias`, `scs_preguntas`) are like event
  names.** Insights filter by them; never change one after a release.
- **The token comes from the build, never from code.** `config/posthog.json`
  holds it, passed with `--dart-define-from-file`. Don't read it in Dart
  elsewhere or add an environment enum: another environment is another file.
- **Web is configured apart.** `PostHogConfig` doesn't reach posthog-js; a web
  build sends only once `web/index.html` loads it with the same choices (see
  the README).
- **Every SDK call goes through `_enqueue`.** It keeps calls in order and
  swallows failures; calling `Posthog()` directly breaks both.

Check: `fvm exec ../../tool/verify.sh --only quiz_analytics_posthog` (flutter analyze --no-pub, flutter test --no-pub).
