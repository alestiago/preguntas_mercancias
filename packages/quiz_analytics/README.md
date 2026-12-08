# quiz_analytics

What the apps count about how they are used, independent of the analytics
provider. Pure Dart, shared by every app.

Not connected to the apps yet: nothing sends events, and no provider implements
`Analytics`.

## Pieces

| Type | What it is |
| --- | --- |
| `AnalyticsEvent` | Sealed catalog of every event the apps may send, each with its name and properties. Reading `analytics_event.dart` shows everything collected |
| `Analytics` | What features call: `track` an event, count a `screen`, and `setEnabled` to follow the user's choice |
| `NoopAnalytics` | Sends nothing: for builds without a provider, tests and screenshots |

A provider (PostHog, for instance) implements `Analytics` in its own package,
so features depend only on this one and changing provider touches no feature.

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
