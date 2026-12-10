# analytics_repository: agent notes

See [README.md](README.md). Rules agents most often get wrong:

- **Repository layer** (ADR 0011), pure Dart, no provider. No Flutter, no
  PostHog or other SDK. A provider implements `AnalyticsClient` in its own
  package (`posthog_analytics_client`), which knows names and properties but
  not the events. Features depend only on this package.
- **The rules live in `AnalyticsRepository`, not in clients**: nothing before
  consent (it starts disabled), the `app` tag on every call, and never
  failing or waiting. `analytics_repository_test.dart` pins them.
- **Event names and property keys are like stored data.** They feed the
  provider's dashboards and funnels; renaming one splits its history in two.
  Never change them after a release. `analytics_event_test.dart` pins them:
  add every new event there.
- **Screen ids are too.** Every screen counted is an `AnalyticsScreen`
  (`analytics_screen.dart`), with an `id` pinned by `analytics_screen_test.dart`.
  A new page needs a new screen there; dialogs and sheets are events, not
  screens.
- **Change events by adding, not renaming.** Events already sent keep their old
  shape in the provider, and old app versions (offline, not updated) keep
  sending it for months. Adding a property or ceasing to send one is safe. To
  rename one, or change what it means, add a new key and stop sending the old
  one; never reuse a key with another meaning. Insights then read both keys.
- **Code says "exam", like the rest of the repo** (`ExamStarted`,
  `exam_started`, `exam_id`). "Simulacro" is only for what the user sees.
- **Every event lives in `analytics_event.dart`** (the class is sealed), so one
  file shows everything collected. No personal data: no names, nothing the user
  typed, no device identifiers.
- **Property values are `String`, `num` or `bool`.** Leave out a fact that
  doesn't apply (`'key': ?value`) instead of sending null.
- **Sending never fails and never waits.** `track` and `screen` return `void`;
  the repository swallows a client's errors, and clients queue events while
  offline. Don't make features await analytics.

Check: `fvm exec ../../../tool/verify.sh --only analytics_repository` (dart analyze, dart test).
