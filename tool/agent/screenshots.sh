#!/usr/bin/env bash
#
# Screenshots of the apps, to see a change and to prove that one changed
# nothing. Each app runs the same journeys (quiz_app_test, runQuizAppScreenshots)
# at three sizes, with fixed data, real fonts and its own configuration.
#
#   tool/agent/screenshots.sh capture <name>   # save screenshots as <name>
#   tool/agent/screenshots.sh compare <name>   # compare the code now with <name>
#   tool/agent/screenshots.sh list             # saved screenshot sets
#
#   --app <app>   only this app (default: every app with test_screenshots/)
#
# Typical use: `capture before`, change the code, `compare before`. Screenshots
# go to build/screenshots/<name>/<app>/; a comparison that fails writes the
# differing images to build/screenshots/<name>/<app>/failures/.
# Compare only on the machine that captured: font rendering differs between
# systems.

set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
readonly repository_root
output_root="$repository_root/build/screenshots"

usage() {
  sed -n '3,18p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

command="${1:-}"
[[ $# -gt 0 ]] && shift
name=""
apps=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --app)
      [[ $# -ge 2 ]] || { echo "--app needs an app" >&2; exit 2; }
      apps+=("${2#apps/}")
      shift 2 ;;
    -h | --help) usage; exit 0 ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) name="$1"; shift ;;
  esac
done

if [[ ${#apps[@]} -eq 0 ]]; then
  for directory in "$repository_root"/apps/*/test_screenshots; do
    [[ -d "$directory" ]] && apps+=("$(basename "$(dirname "$directory")")")
  done
fi

flutter_cmd=(flutter)
if command -v fvm >/dev/null 2>&1; then
  flutter_cmd=(fvm flutter)
fi

run() {
  local app="$1" update="$2" directory="$output_root/$name/$1"
  local app_root="$repository_root/apps/$app"
  local arguments=(test --no-pub test_screenshots)
  [[ "$update" == true ]] && arguments+=(--update-goldens)
  mkdir -p "$directory"
  rm -rf "${app_root:?}/test_screenshots/failures" "${directory:?}/failures"
  local status=0
  (cd "$app_root" && SCREENSHOT_DIRECTORY="$directory" "${flutter_cmd[@]}" "${arguments[@]}") \
    > "$directory/run.log" 2>&1 || status=$?
  if [[ -d "$app_root/test_screenshots/failures" ]]; then
    mv "$app_root/test_screenshots/failures" "$directory/failures"
  fi
  return "$status"
}

case "$command" in
  capture)
    [[ -n "$name" ]] || { usage >&2; exit 2; }
    for app in "${apps[@]}"; do
      if run "$app" true; then
        echo "$app: $(find "$output_root/$name/$app" -maxdepth 1 -name '*.png' | wc -l | tr -d ' ') screenshots in build/screenshots/$name/$app/"
      else
        echo "$app: capture failed. See build/screenshots/$name/$app/run.log" >&2
        exit 1
      fi
    done ;;
  compare)
    [[ -n "$name" ]] || { usage >&2; exit 2; }
    failed=false
    for app in "${apps[@]}"; do
      [[ -d "$output_root/$name/$app" ]] || {
        echo "No screenshots called '$name' for $app. Run: $0 capture $name" >&2
        exit 2
      }
      if run "$app" false; then
        echo "$app: identical to '$name'."
      else
        failed=true
        echo "$app: differs from '$name' (or failed). Differing images:"
        find "$output_root/$name/$app/failures" -name '*_isolatedDiff.png' 2>/dev/null \
          | sed 's#.*/##; s#_isolatedDiff.png##; s#^#  #' | sort
        echo "  Images: build/screenshots/$name/$app/failures/  Log: build/screenshots/$name/$app/run.log"
      fi
    done
    [[ "$failed" == false ]] ;;
  list)
    ls -1 "$output_root" 2>/dev/null || echo "No screenshots yet." ;;
  *)
    usage >&2
    exit 2 ;;
esac
