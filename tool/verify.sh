#!/usr/bin/env bash
#
# Repository quality gate: resolve locked dependencies, check formatting,
# links and package boundaries, regenerate checked-in files and fail on drift,
# analyze, and run tests in random order.
#
#   fvm exec ./tool/verify.sh                       # every package (what CI runs)
#   fvm exec ./tool/verify.sh --only backend        # TypeScript workspace and Dart API client
#   fvm exec ./tool/verify.sh --only pm_app         # chosen packages (repeatable)
#   fvm exec ./tool/verify.sh --changed             # packages changed vs. base, plus dependents
#   fvm exec ./tool/verify.sh --changed --base main # choose the base ref (default: origin/main)
#   ./tool/verify.sh --changed --dry-run            # only print the selected packages
#   fvm exec ./tool/verify.sh --verbose             # stream every command's output
#
# Prints one line per step; a failing step prints its output. The full output is
# in build/verify.log. --changed covers commits since the merge base, staged and
# unstaged edits, and untracked files. Changes to tool/, .github/, .fvmrc, the
# root pubspec or analysis_options.yaml select every package. Docs-only changes
# select none.

set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly repository_root
# shellcheck source=tool/packages.sh
source "$repository_root/tool/packages.sh"

usage() {
  sed -n '3,19p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

backend=false
mode="all"
only=""
dry_run=false
verbose=false
base_ref="${VERIFY_BASE:-origin/main}"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --only)
      [[ $# -ge 2 ]] || { echo "--only needs a package" >&2; exit 2; }
      mode="only"
      if [[ "$2" == backend ]]; then
        backend=true
        only="$only services/api/client/dart"
      else
        only="$only $(pm_normalize_package "$2")"
      fi
      shift 2 ;;
    --changed)
      mode="changed"
      shift ;;
    --dry-run)
      dry_run=true
      shift ;;
    --verbose)
      verbose=true
      shift ;;
    --base)
      [[ $# -ge 2 ]] || { echo "--base needs a ref" >&2; exit 2; }
      base_ref="$2"
      shift 2 ;;
    -h | --help)
      usage
      exit 0 ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 2 ;;
  esac
done

changed_files() {
  local merge_base
  if ! merge_base="$(git -C "$repository_root" merge-base "$base_ref" HEAD 2>/dev/null)"; then
    echo "Cannot find merge base with '$base_ref'; pass --base <ref>." >&2
    exit 2
  fi
  {
    git -C "$repository_root" diff --name-only "$merge_base"
    git -C "$repository_root" ls-files --others --exclude-standard
  } | sort -u
}

case "$mode" in
  all)
    backend=true
    selected="${PM_ALL_PACKAGES[*]}" ;;
  only)
    selected="$(pm_canonical_order "$only")" ;;
  changed)
    touched=""
    changes="$(changed_files)"
    while IFS= read -r file; do
      [[ -n "$file" ]] || continue
      case "$file" in
        tool/* | .github/* | .fvmrc | analysis_options.yaml | pubspec.yaml | pubspec.lock)
          backend=true
          touched="${PM_ALL_PACKAGES[*]}"
          break ;;
        services/api/* | packages/ts/* | apps/admin/* | pnpm-workspace.yaml | firebase.emulators.json | .npmrc)
          [[ "$file" == *.md ]] || backend=true ;;
      esac
      for package in "${PM_ALL_PACKAGES[@]}"; do
        if [[ "$file" == "$package/"* ]] && ! pm_list_contains "$package" "$touched"; then
          touched="$touched $package"
        fi
      done
    done <<< "$changes"
    if [[ "$touched" == "${PM_ALL_PACKAGES[*]}" ]]; then
      selected="$touched"
    else
      if [[ "$backend" == true ]]; then touched="$touched services/api/client/dart"; fi
      selected="$(pm_expand_with_dependents "$touched")"
    fi ;;
esac

scope="$selected"
if [[ "$backend" == true ]]; then scope="$scope backend"; fi

if [[ -z "${selected// /}" ]]; then
  echo "No package changes relative to $base_ref; nothing to verify."
  exit 0
fi

if [[ "$dry_run" == true ]]; then
  echo "$scope"
  exit 0
fi

log_file="$repository_root/build/verify.log"
mkdir -p "$(dirname "$log_file")"
: > "$log_file"
step_output="$(mktemp)"
trap 'rm -f "$step_output"' EXIT

# Runs a command as one step: prints its name, result, time and a short summary,
# and its whole output when it fails.
step() {
  local name="$1"
  shift
  local started=$SECONDS status=0 summary=""
  printf '%-52s ' "$name"
  echo "==> $name" >> "$log_file"
  if [[ "$verbose" == true ]]; then
    echo
    "$@" 2>&1 | tee "$step_output" || status=$?
  else
    "$@" > "$step_output" 2>&1 || status=$?
  fi
  cat "$step_output" >> "$log_file"
  if [[ "$status" -ne 0 ]]; then
    printf 'FAILED (%ss)\n\n' "$((SECONDS - started))"
    [[ "$verbose" == true ]] || cat "$step_output"
    echo
    echo "Full output: $log_file"
    exit "$status"
  fi
  summary="$(grep -oE '\+[0-9]+: All tests passed' "$step_output" | tail -1 | sed -E 's/\+([0-9]+).*/\1 tests/' || true)"
  printf 'ok (%ss)%s\n' "$((SECONDS - started))" "${summary:+, $summary}"
}

check_boundaries() {
  pm_check_package_list
  pm_check_boundaries
  pm_check_database_imports
  pm_check_reexported_dependencies
  pm_check_web_runtime
}

check_formatting() {
  local pathspecs=() files=() file package
  if [[ "$mode" == "all" ]]; then
    pathspecs=('*.dart')
  else
    for package in $selected; do
      pathspecs+=("$package/*.dart")
    done
  fi
  while IFS= read -r file; do
    if [[ -f "$repository_root/$file" ]]; then
      files+=("$repository_root/$file")
    fi
  done < <(
    git -C "$repository_root" ls-files \
      --cached --others --exclude-standard -- "${pathspecs[@]}"
  )
  if [[ ${#files[@]} -gt 0 ]]; then
    dart format --output=none --set-exit-if-changed "${files[@]}"
  fi
}

# Prints a fingerprint of the generated files of the selected packages.
generated_fingerprint() {
  local paths=() package path file
  for package in $selected; do
    for path in $(pm_generated_paths "$package"); do
      paths+=("$path")
    done
  done
  [[ ${#paths[@]} -gt 0 ]] || return 0
  git -C "$repository_root" ls-files --cached --others --exclude-standard \
    -- "${paths[@]}" | sort | while IFS= read -r file; do
    if [[ -f "$repository_root/$file" ]]; then
      echo "$file $(git -C "$repository_root" hash-object "$file")"
    else
      echo "$file deleted"
    fi
  done
}

# Fails if regenerating changes a generated file. Compares with the working
# tree, so nothing needs to be staged first.
check_generated() {
  local before after
  before="$(generated_fingerprint)"
  # shellcheck disable=SC2086
  "$repository_root/tool/regen.sh" $selected || return $?
  after="$(generated_fingerprint)"
  if [[ "$before" != "$after" ]]; then
    echo "Regenerating changed these files. They are now up to date; review them:"
    diff <(echo "$before") <(echo "$after") | sed -n 's/^> //p' | cut -d' ' -f1
    return 1
  fi
}

in_directory() {
  local directory="$1"
  shift
  (cd "$repository_root/$directory" && "$@")
}

analyze() {
  if pm_is_dart_package "$1"; then
    in_directory "$1" dart analyze
  else
    in_directory "$1" flutter analyze --no-pub
  fi
}

run_tests() {
  if pm_is_dart_package "$1"; then
    in_directory "$1" dart test --test-randomize-ordering-seed=random
  else
    in_directory "$1" flutter test --no-pub --test-randomize-ordering-seed=random
  fi
}

echo "Verifying: $scope"
step "Package list, boundaries and web runtime" check_boundaries
step "Resolve locked dependencies" in_directory . flutter pub get --enforce-lockfile
step "Formatting" check_formatting
step "Documentation links" dart run "$repository_root/tool/check_links.dart"
if pm_list_contains services/api/client/dart "$selected"; then
  step "Resolve backend dependencies" in_directory . pnpm install --frozen-lockfile
fi
step "Generated files" check_generated
if [[ "$backend" == true ]]; then
  step "Backend checks, emulator tests and builds" in_directory . ./tool/backend/verify.sh
fi
for package in $selected; do
  step "Analyze $package" analyze "$package"
  step "Test $package" run_tests "$package"
done
echo "All checks passed. Full output: $log_file"
