# pm_app

Preguntas Mercancías: the mercancías product. The features are in
[`quiz_app`](../../packages/quiz_app/). This package adds what is specific to it:

| Path | Responsibility |
| --- | --- |
| `lib/src/pm_configuration.dart` | Title, bank, storage name and onboarding copy |
| `lib/src/theme/` | Brand colors |
| `lib/src/onboarding/` | The truck illustration |
| `assets/`, `android/`, `web/` | Art and platform runners |

## Run

```sh
fvm flutter pub get --enforce-lockfile
fvm flutter run -d chrome
```

Use `fvm flutter run` with an available Android device to run the Android app.
