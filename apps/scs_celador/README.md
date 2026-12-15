# Preguntas SCS Celador

Unofficial Spanish Flutter app for the [Celador/a question bank](../../packages/questions_bank/scs_celador_questions_bank/).
The temporary screen shows the product name and credits. The app bundles the
questions and glossary for later integration with the shared quiz features.
It has no accounts, analytics, purchases or local progress yet.

Android and iOS use `com.alestiago.preguntas.scs.celador`. The source for
the app and launcher icons is [branding/icon.svg](branding/icon.svg).
Select a signing team in Xcode before deploying to a physical iOS device.

From this directory, run the web app with

```sh
fvm flutter pub get --enforce-lockfile
fvm flutter run -d chrome
```

For Android or iOS, replace `chrome` with the device ID from
`fvm flutter devices`. From the repository root, regenerate assets and
Spanish localizations and check this app with

```sh
fvm exec ./tool/regen.sh scs_celador
fvm exec ./tool/verify.sh --only scs_celador
```
