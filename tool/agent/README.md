# Agent tools

Scripts that make day-to-day work faster, written for coding agents and useful
to people too. They are not part of the quality gate: CI never runs them.

| Tool | What it does |
| --- | --- |
| `screenshots.sh` | Screenshot sets of every app; compare before and after a change |
| `web_screenshot.sh` | Builds an app for the web (`lib/main_development.dart` where there is one, so sign-in uses repaso-stg) and captures it in Chrome, optionally after clicks, hovers and typing (`--step`), printing page console errors |
| `capture_page.dart` | Drives Chrome through its DevTools protocol (used by `web_screenshot.sh`) |
| `new_package.sh` | Creates a workspace package. Use `--in repositories` for domain repositories and `--in clients` for SDK implementations (ADR 0011). Add `--flutter` for Flutter packages. |
| `prepare_illustration.py` | Turns a drawing on paper into an asset: removes the paper and its shadows, crops the empty space and scales it (to `build/illustrations/`) |

The skill in `.claude/skills/run-app/` explains when to use which.

## Improving them

You may edit these tools or add new ones whenever that makes a task easier or
faster. Keep them safe and dependable for the next person:

- **Prove it works** before relying on it: run it, including a case that must
  fail, and say so in the commit.
- **Never destructive.** Write to `build/` (ignored by git) or a temp folder.
  Guard every `rm` (`"${variable:?}"`). Don't touch tracked files unless that is
  the tool's job, like `new_package.sh`.
- **Plain dependencies**: bash 3.2 (the macOS default), git, FVM, Dart, python3.
  Dart scripts use only `dart:` libraries, so they run without `pub get`. A tool
  that needs more adds it to `profiles/preguntas-mercancias.yaml` (nido), as
  `prepare_illustration.py` does with Pillow, and says so when it is missing.
- **Document it**: a usage comment at the top, a row in the table above, and the
  skill if it changes how to run or look at an app.
- **Shared gate scripts stay in `tool/`** (`verify.sh`, `regen.sh`,
  `bootstrap.sh`): CI, nido and people call them, so change them with extra care.
