# scs_preguntas

Preguntas SCS Enfermería: the 540 questions of the nursing list of the Servicio
Canario de la Salud. Unofficial. The features are in
[`quiz_app`](../../packages/quiz_app/) and the questions in
[`scs_enfermero_questions_bank`](../../packages/scs_enfermero_questions_bank/).
This package adds what is specific to it:

| Path | Responsibility |
| --- | --- |
| `lib/src/scs_configuration.dart` | Title, bank, storage name, credits and onboarding copy |
| `lib/src/theme/` | Brand colors |
| `android/`, `web/` | Platform runners |

Android application ID: `com.alestiago.scs_preguntas`. The launcher and web
icons are Flutter's defaults until the app has its own.

## Run

```sh
fvm flutter pub get --enforce-lockfile
fvm flutter run -d chrome
```

Use `fvm flutter run` with an available Android device to run the Android app.
