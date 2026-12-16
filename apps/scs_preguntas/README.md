# scs_preguntas

Preguntas SCS Enfermería: the 540 questions of the nursing list of the Servicio
Canario de la Salud. Unofficial. The features are in
[`quiz_app`](../../packages/quiz_app/) and the questions in
[`scs_enfermero_questions_bank`](../../packages/questions_bank/scs_enfermero_questions_bank/).
This package adds what is specific to it:

| Path | Responsibility |
| --- | --- |
| `lib/src/scs_configuration.dart` | Bank, storage name, illustrations, and where each string goes |
| `lib/l10n/app_es.arb` | The app's own strings: title, credits and onboarding copy (`ScsLocalizations`) |
| `lib/src/theme/` | Brand colors |
| `android/`, `ios/`, `web/` | Platform runners |

Android application ID and iOS bundle ID: `com.alestiago.preguntas.scs.enfermeria`.
Each product uses `com.alestiago.preguntas.<product>`. The ID is fixed once the
app is published on either store. The Android launcher and web icons are Flutter's
defaults. The iOS icon is a temporary black "SCS" on white. Both stay until the
app has its own.

## Run

```sh
fvm flutter pub get --enforce-lockfile
fvm flutter run -d chrome
```

Use `fvm flutter run` with an available Android device to run the Android app.

## iOS and TestFlight

Builds use Swift Package Manager (no CocoaPods) and need Xcode. Run on a
simulator with `fvm flutter run -d <simulator>`.

To upload a build:

1. Raise the build number (`+N` in `version:` in `pubspec.yaml`). Every upload
   needs a higher one.
2. The first time, open `ios/Runner.xcworkspace` in Xcode and choose your team
   under Runner → Signing & Capabilities. Leave automatic signing on.
3. Run `fvm flutter build ipa --release --dart-define-from-file=../../config/posthog.json`.
   The file holds the analytics project token; without it, the build sends
   nothing (see [posthog_analytics_client](../../packages/clients/posthog_analytics_client/README.md)).
4. Upload `build/ios/ipa/*.ipa` with Apple's Transporter app, or open the
   archive in Xcode → Organizer → Distribute App.

`Info.plist` sets `ITSAppUsesNonExemptEncryption` to `false` (the app uses no
encryption of its own), so App Store Connect doesn't ask about export
compliance on each build.
