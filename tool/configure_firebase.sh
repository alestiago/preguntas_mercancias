#!/usr/bin/env bash
# Regenerates each app's Firebase options from the Firebase projects:
#   apps/<app>/lib/firebase_options_development.dart  (repaso-stg)
#   apps/<app>/lib/firebase_options_production.dart   (repaso-prod-9dcc3)
#
# Usage (from the repo root, signed in to the Firebase CLI):
#   fvm exec ./tool/configure_firebase.sh
#
# FlutterFire registers any Android or iOS app the project is missing. It runs
# in a temporary project so that only the Dart file reaches the repo: both
# environments share each app's package and bundle IDs, so a
# google-services.json or GoogleService-Info.plist in the runner could only
# describe one of them. Both apps share one web app per project.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# <environment> <project id> <web app id>
environments=(
  "development repaso-stg 1:922599622678:web:a591b3c21a24cb3ad58d37"
  "production repaso-prod-9dcc3 1:710484977380:web:dbdfb416e3644d3538eef1"
)
# <app> <display name> <android package> <iOS bundle id, or - without a runner>
apps=(
  "pm_app Mercancías com.alestiago.preguntas_mercancias -"
  "scs_preguntas Enfermería com.alestiago.preguntas.scs.enfermeria com.alestiago.preguntas.scs.enfermeria"
)

for app_line in "${apps[@]}"; do
  read -r app name android ios <<<"$app_line"
  for environment_line in "${environments[@]}"; do
    read -r environment project web <<<"$environment_line"
    echo "== $app ($environment: $project)"
    dir="$work/$app-$environment"
    mkdir -p "$dir/lib"
    printf 'name: %s\nenvironment:\n  sdk: ^3.0.0\ndependencies:\n  flutter:\n    sdk: flutter\n  firebase_core: any\n' \
      "$app" >"$dir/pubspec.yaml"
    platforms=android,web
    ios_args=()
    if [[ "$ios" != - ]]; then
      platforms=android,ios,web
      ios_args=(--ios-bundle-id="$ios")
    fi
    (cd "$dir" && dart pub global run flutterfire_cli:flutterfire configure \
      --yes --project="$project" --platforms="$platforms" \
      --display-name="$name" --web-app-id="$web" \
      --android-package-name="$android" ${ios_args[@]+"${ios_args[@]}"} \
      --out="lib/firebase_options_$environment.dart") |
      grep -E '^(android|ios|web) ' || true
    out="$root/apps/$app/lib/firebase_options_$environment.dart"
    cp "$dir/lib/firebase_options_$environment.dart" "$out"
    dart format "$out" >/dev/null
  done
done
