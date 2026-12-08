# Preguntas Mercancias Widgetbook

Interactive catalog of the `ui_kit` design system and the reusable widgets in
`quiz_app`. `pm_app` has no widgets of its own; its configuration feeds the
onboarding story.

The use-case sources under `src/<package>/lib/src` mirror
the source trees. They import the real widgets through `package:ui_kit/ui_kit.dart`
and the `component_library.dart` of `quiz_app` and `pm_app`;
they do not copy widget implementations.

## Run

From this directory, resolve the locked dependencies and launch the web app:

```sh
fvm flutter pub get --enforce-lockfile
fvm flutter run -d chrome -t src/main.dart
```

Callbacks display a floating `SnackBar` naming the callback and its value.
Use the Widgetbook knobs panel to vary the inputs that affect each component.

## Verify

```sh
fvm flutter analyze --no-pub
fvm flutter test --no-pub --test-randomize-ordering-seed=random
```

The repository-wide `fvm exec ./tool/verify.sh` command also checks this app.
