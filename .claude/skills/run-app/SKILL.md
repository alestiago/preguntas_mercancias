---
name: run-app
description: Run one of this repository's apps (apps/*) and look at it - real screenshots in Chrome, screenshot sets to compare before and after a change, or an interactive session on web or Android. Use it to see a change working in the app, not only in tests, or to prove a change didn't alter the UI.
---

# Run and look at an app

The apps are in `apps/` (`pm_app` and `scs_preguntas`). Run commands from the repository root
with FVM, and pick the cheapest tool that answers your question.

| You want to | Use | Time |
| --- | --- | --- |
| Prove a change didn't alter the UI, or see what it altered | `tool/agent/screenshots.sh` | ~20 s |
| See the real app as a browser draws it | `tool/agent/web_screenshot.sh` | ~1 min with a build |
| Click around yourself | `fvm flutter run` | interactive |

## Admin portal and API

Run `./tool/agent/backend.sh start` and `./tool/agent/seed_backend.sh --scenario all` from the repository root. Open [the local admin portal](http://127.0.0.1:3000) with fake staff and Firebase demo data. Check `./tool/agent/backend.sh status` and `./tool/agent/backend.sh logs`. Stop services with `./tool/agent/backend.sh stop` when done. See [the agent tools](../../../tool/agent/README.md#local-backend) for setup.

## Compare before and after (most changes)

```sh
fvm exec ./tool/agent/screenshots.sh capture before   # before you change anything
# ...change the code...
fvm exec ./tool/agent/screenshots.sh compare before
```

- 15 journeys × 3 viewports (phone, tablet, large text), with the app's real
  questions and fixed data, so any difference is a real one.
- Results in `build/screenshots/<name>/<app>/`. When `compare` fails, open the
  `*_isolatedDiff.png` files in `failures/` with the Read tool. A change you
  meant is fine: capture again with a new name.
- The journeys are in `packages/quiz_app_test/lib/src/quiz_app_screenshots.dart`
  and move through the app with `QuizAppRobot`. Add a journey there when you
  build a screen; every app gets it.
- Compare only on the machine that captured: fonts render differently elsewhere.

## The real app in Chrome

```sh
fvm exec ./tool/agent/web_screenshot.sh pm_app                    # builds, then captures
fvm exec ./tool/agent/web_screenshot.sh pm_app --no-build --size 1000x700
```

Saves `build/web_screenshots/pm_app.png`, then read it with the Read tool. It
uses a fresh browser profile, so the app opens on onboarding.

To check a flow in the real app (real Drift database, real assets), add steps:

```sh
d=build/web_screenshots
fvm exec ./tool/agent/web_screenshot.sh pm_app --no-build --out $d/last.png \
  --step click:361,31 --step wait:4 \
  --step click:299,27 --step wait:3 --step "type:16/1987" --step wait:3 \
  --step shot:$d/search.png
```

At 400x800 that skips onboarding, opens the search and searches a law. Steps
are `click:X,Y`, `type:TEXT`, `wait:SECONDS` and `shot:FILE.png`. Coordinates
come from a previous capture: the web build draws with other fonts than the
test screenshots, so positions differ slightly. Quote a step with spaces, and
give `--out` a file no step writes. Console errors of the page are printed. It waits until
Flutter has drawn (`tool/agent/capture_page.dart` drives Chrome through its
DevTools protocol), so a blank image means the app failed to start: run it
interactively to see the error.

## Interactive

Run `lib/main_development.dart`: it signs in with the development Firebase
project (repaso-stg). `lib/main.dart` signs in with production
(repaso-prod-9dcc3) and creates a real guest user there on every fresh run.

```sh
cd apps/pm_app
fvm flutter run -d chrome -t lib/main_development.dart                # web
fvm flutter run -d web-server --web-hostname localhost --web-port 5111 \
  -t lib/main_development.dart
```

Android (not set up on every machine: `fvm flutter emulators` lists none if no
emulator exists):

```sh
fvm flutter emulators                       # list
fvm flutter emulators --create --name pixel # create one, once
fvm flutter emulators --launch pixel
fvm flutter run -d emulator-5554 -t lib/main_development.dart
~/Library/Android/sdk/platform-tools/adb exec-out screencap -p > build/android.png
```

## Pitfalls

- A test render is not the app: tests use fake stores and no real database.
  Use `web_screenshot.sh` when storage, assets or the web build matter.
- `flutter run` holds the terminal. Run it in the background and stop it when
  done, or prefer the scripts above.
- Never edit generated files to make a screen work; see the root CLAUDE.md.
