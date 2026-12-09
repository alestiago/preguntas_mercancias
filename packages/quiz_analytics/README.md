# quiz_analytics

What the apps count about how they are used, independent of the analytics
provider. Pure Dart, shared by every app.

Each app passes its `Analytics` to `runQuizApp`, and features read it from the
context. The PostHog provider is
[`quiz_analytics_posthog`](../quiz_analytics_posthog/). Nothing sends yet: no
feature tracks an event, and providers start disabled until the user's choice,
which doesn't exist yet, enables them.

## Pieces

| Type | What it is |
| --- | --- |
| `AnalyticsEvent` | Sealed catalog of every event the apps may send, each with its name and properties. Reading `analytics_event.dart` shows everything collected |
| `AnalyticsScreen` | Every screen the apps count, each with its `id` in the provider |
| `Analytics` | What features call: `track` an event, count a `screen`, and `setEnabled` to follow the user's choice |
| `NoopAnalytics` | Sends nothing: for builds without a provider, tests and screenshots |

A provider (PostHog, for instance) implements `Analytics` in its own package,
so features depend only on this one and changing provider touches no feature.

## Screens

Screens are counted by `quiz_app`'s navigator observer, not by features:
each page declares its `AnalyticsScreen`, and the observer counts it when it
opens and when the user comes back to it.

## Example

```dart
// In a bloc, which receives Analytics like any other dependency:
_analytics.track(
  ExamFinished(
    examId: exam.id,
    questionCount: result.questionCount,
    correctAnswers: result.correctAnswers,
    passed: result.passed,
  ),
);
```

`track` returns nothing on purpose: a feature never waits for the network or
fails because the provider did.
