# posthog_analytics_client

The PostHog `AnalyticsClient` of [`analytics_repository`](../../repositories/analytics_repository/),
a data client (ADR 0011). An app picks its `PostHogProject`, which starts a
`PostHogAnalyticsClient` that sends the repository's calls
there, anonymously. Only apps depend on this package; features depend on
`analytics_repository` alone and receive an `AnalyticsRepository`.

## The project

Both apps share one project on PostHog's EU cloud (the free plan has one):
project 389706, at <https://eu.posthog.com/project/389706>. Every event carries
an `app` property (`preguntas_mercancias` or `scs_preguntas`), so filter
insights by it.

Its token is in [`config/posthog.json`](../../../config/posthog.json). PostHog
project tokens are public by design (every installed app carries one), so it
is committed. Only builds that pass it send:

```sh
cd apps/scs_preguntas
fvm flutter build appbundle --dart-define-from-file=../../config/posthog.json
fvm flutter build ipa --release --dart-define-from-file=../../config/posthog.json
```

`flutter run`, tests and screenshots get no token, so `PostHogProject.fromEnvironment()`
is `PostHogProject.none()` and they use `NoopAnalyticsClient`. A staging project later
is another file with another token: no code changes.

## Usage

```dart
void main() => runQuizApp(
  scsConfiguration,
  analytics: AnalyticsRepository(
    client: PostHogProject.fromEnvironment().startClient(),
    app: 'scs_preguntas',
  ),
);
```

`PostHogProject(token: ...)` names a project by hand, for instance a test
project in a profile build.

## What it sends

Nothing until `setEnabled(true)`: it starts opted out, and the user's choice
enables it (and `AnalyticsRepository` drops every call until then). Then, only
the events in `analytics_repository`'s catalog and the screens counted through
`AnalyticsRepository.screen`, each with its `app`, plus the device and app
properties PostHog adds to every event (OS, app version, screen size).
`PostHogAnalyticsClient.configuration` turns off everything else:

| Off | Why |
| --- | --- |
| Person profiles (`PostHogPersonProfiles.never`) | Events stay anonymous; nobody is identified |
| GeoIP | No location derived from the IP address |
| Lifecycle events, session replay, surveys, feature flags | Every event sent is one in the catalog; no requests the apps don't use |

The project also has to discard IP addresses: turn on "Discard client IP data"
in its settings.

## Behavior

- `startClient` sets up the SDK without waiting for it. Calls made
  meanwhile wait for setup.
- Calls reach the SDK in the order they were made, so `setEnabled(false)`
  takes effect before any event tracked after it.
- A failing call is logged (`dart:developer`, name `posthog_analytics_client`)
  and skipped. `capture`, `screen` and `setEnabled` never throw.
- After setup it opts out again, because the SDK remembers an opt-in across
  launches: the app's setting decides.
- While offline, the native SDKs keep events on disk and send them later.

## Platforms

- **Android** (both apps): the `INTERNET` permission and
  `com.posthog.posthog.AUTO_INIT = false` in `android/app/src/main/AndroidManifest.xml`.
- **iOS** (`scs_preguntas`): `com.posthog.posthog.AUTO_INIT = false` in
  `ios/Runner/Info.plist`. The SDK supports Swift Package Manager, which the
  runner uses.
- **Web: sends nothing yet.** The SDK ignores `setup` on web; it needs
  posthog-js loaded and configured in `web/index.html`, which the apps don't
  do. Doing it means making the same choices there: `api_host`
  `https://eu.i.posthog.com`, `person_profiles: 'never'`, `autocapture: false`,
  `capture_pageview: false`, `capture_pageleave: false`,
  `disable_session_recording: true`, `disable_surveys: true`,
  `advanced_disable_feature_flags: true` and
  `opt_out_capturing_by_default: true`. Check them against posthog-js's docs.
