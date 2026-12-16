# analytics_repository

What the apps count about how they are used, independent of the provider.
Pure Dart, shared by every app. The repository layer of
[ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md).

Each app passes an `AnalyticsRepository` over its provider's client to
`runQuizApp`, and features read it from the context. The PostHog client is
[`posthog_analytics_client`](../../clients/posthog_analytics_client/). Nothing sends
yet: no feature tracks an event, and the repository starts disabled until the
user's choice, which doesn't exist yet, enables it.

## Pieces

| Type | What it is |
| --- | --- |
| `AnalyticsEvent` | Sealed catalog of every event the apps may send, each with its name and properties. Reading `analytics_event.dart` shows everything collected |
| `AnalyticsScreen` | Every screen the apps count, each with its `id` in the provider |
| `AnalyticsRepository` | What features call: `track` an event, count a `screen`, and `setEnabled` to follow the user's choice |
| `AnalyticsClient` | What a provider implements: `capture` a name with properties, `screen`, `setEnabled`. It knows nothing of the catalog |
| `NoopAnalyticsClient` | Sends nothing: for builds without a provider, tests and screenshots |

## Rules every provider gets

`AnalyticsRepository` applies them, so a provider can't forget one:

- **Nothing before consent.** It starts disabled and drops every call until
  `setEnabled(true)`.
- **Every call says which app sent it**, as the `app` property.
- **It never fails and never waits.** `track` and `screen` return nothing, and
  a client's error is logged and skipped.

## Screens

Screens are counted by `quiz_app`'s navigator observer, not by features: each
page declares its `AnalyticsScreen`, and the observer counts it when it opens
and when the user comes back to it.

## Example

```dart
// In main:
runQuizApp(
  configuration,
  analytics: AnalyticsRepository(
    client: PostHogProject.fromEnvironment().startClient(),
    app: 'scs_preguntas',
  ),
);

// In a bloc, which receives the repository like any other:
_analytics.track(
  ExamFinished(
    examId: exam.id,
    questionCount: result.questionCount,
    correctAnswers: result.correctAnswers,
    passed: result.passed,
  ),
);
```

Tests build the real repository over `FakeAnalyticsClient` from
`quiz_app_test` (`enabledTestAnalytics`), and check what reached the client.
