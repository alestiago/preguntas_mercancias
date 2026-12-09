# pm_app

Preguntas Mercancías: the mercancías product. The features are in
[`quiz_app`](../../packages/quiz_app/). This package adds what is specific to it:

| Path | Responsibility |
| --- | --- |
| `lib/src/pm_configuration.dart` | Bank, storage name, illustrations, and where each string goes |
| `lib/l10n/app_es.arb` | The app's own strings: title and onboarding copy (`PmLocalizations`) |
| `lib/src/theme/` | Brand colors |
| `assets/`, `android/`, `web/` | Art and platform runners |

## Icon

`app_icon/` holds the icon at every size, the source of the Android launcher
icons and the web icons. Nothing reads it at build time: copy a changed icon
into `android/` and `web/` by hand.

## Run

```sh
fvm flutter pub get --enforce-lockfile
fvm flutter run -d chrome
```

Use `fvm flutter run` with an available Android device to run the Android app.
