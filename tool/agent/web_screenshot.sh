#!/usr/bin/env bash
#
# Builds an app for the web, serves it, and saves what Chrome shows on first
# launch (a fresh profile, so onboarding appears).
#
#   tool/agent/web_screenshot.sh <app> [--size 400x800] [--out file.png] [--no-build]
#       [--step <step>]...
#
# Steps move through the real app before the final capture: click:X,Y,
# type:TEXT, wait:SECONDS and shot:FILE.png (see capture_page.dart). Console
# errors of the page are printed. Example, at 400x800:
#
#   tool/agent/web_screenshot.sh pm_app --no-build --step click:200,700 \
#       --step wait:1 --step shot:build/web_screenshots/after_click.png
#
# Default output: build/web_screenshots/<app>.png. Needs Google Chrome and
# python3. For interactive runs, use `fvm flutter run -d chrome` in apps/<app>.

set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
readonly repository_root

app="${1:-}"
[[ -n "$app" && "$app" != -* ]] || { sed -n '3,18p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
shift
size="400x800"
out="$repository_root/build/web_screenshots/$app.png"
build=true
steps=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --size) size="$2"; shift 2 ;;
    --out) out="$2"; shift 2 ;;
    --no-build) build=false; shift ;;
    --step) steps+=(--step "$2"); shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

app_root="$repository_root/apps/$app"
[[ -d "$app_root" ]] || { echo "No app at apps/$app" >&2; exit 2; }

flutter_cmd=(flutter)
command -v fvm >/dev/null 2>&1 && flutter_cmd=(fvm flutter)

# The development entry point, where an app has one, keeps the guest sessions
# these runs start in the development Firebase project (repaso-stg).
target=lib/main.dart
[[ -f "$app_root/lib/main_development.dart" ]] && target=lib/main_development.dart

if [[ "$build" == true ]]; then
  echo "==> Building $app ($target) for the web"
  (cd "$app_root" && "${flutter_cmd[@]}" build web --no-web-resources-cdn \
    --target "$target" >/dev/null)
fi

port="$(python3 -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])')"
python3 -m http.server "$port" --bind 127.0.0.1 --directory "$app_root/build/web" \
  >/dev/null 2>&1 &
server=$!
disown "$server"
trap 'kill "$server" 2>/dev/null || true' EXIT

for _ in $(seq 1 50); do
  curl -fs "http://127.0.0.1:$port/" >/dev/null && break
  sleep 0.1
done

mkdir -p "$(dirname "$out")"
dart run "$repository_root/tool/agent/capture_page.dart" \
  "http://127.0.0.1:$port/" "$out" "${size%x*}" "${size#*x}" ${steps[@]+"${steps[@]}"}
echo "Saved $out"
