#!/usr/bin/env bash
# Shared package metadata for the scripts in tool/. Source it; don't execute it.
# Keep it compatible with bash 3.2 (the macOS default): no associative arrays.
#
# To add a package or app, add it to `workspace:` in the root pubspec.yaml.
# Everything else is read from its files: pubspec.yaml (Flutter or Dart,
# dependents), l10n.yaml, build_runner, drift_schemas/,
# tools/compile_question_assets.dart and tools/analyze_questions.dart.

# The repository root: set by the scripts in tool/, else the working directory.
pm_root() {
  echo "${repository_root:-$PWD}"
}

# The workspace members, in the order of the root pubspec.yaml: dependencies
# before their dependents.
pm_workspace_packages() {
  sed -n '/^workspace:/,/^[^ ]/s/^  - //p' "$(pm_root)/pubspec.yaml"
}

# shellcheck disable=SC2207 # Package paths contain no spaces.
readonly PM_ALL_PACKAGES=($(pm_workspace_packages))

# Packages resolved, analyzed and tested with plain Dart instead of Flutter.
pm_is_dart_package() {
  ! grep -Eq '^[[:space:]]+sdk:[[:space:]]+flutter' "$(pm_root)/$1/pubspec.yaml"
}

# Repo-relative packages the given one depends on through path dependencies.
pm_direct_dependencies() {
  local root relative
  root="$(cd "$(pm_root)" && pwd -P)"
  sed -n 's/^[[:space:]]*path:[[:space:]]*//p' "$root/$1/pubspec.yaml" |
    while IFS= read -r relative; do
      (cd "$root/$1/$relative" && pwd -P) | sed "s|^$root/||"
    done
}

# Packages that depend on the given one, directly or indirectly.
pm_dependents() {
  local found="" package dependency
  # PM_ALL_PACKAGES is in dependency order, so one pass finds indirect ones too.
  for package in "${PM_ALL_PACKAGES[@]}"; do
    for dependency in $(pm_direct_dependencies "$package"); do
      if [[ "$dependency" == "$1" ]] || pm_list_contains "$dependency" "$found"; then
        found="${found:+$found }$package"
        break
      fi
    done
  done
  echo "$found"
}

pm_has_build_runner() {
  grep -Eq '^[[:space:]]+build_runner:' "$(pm_root)/$1/pubspec.yaml"
}

pm_has_l10n() {
  [[ -f "$(pm_root)/$1/l10n.yaml" ]]
}

pm_has_question_compiler() {
  [[ -f "$(pm_root)/$1/tools/compile_question_assets.dart" ]]
}

# Banks whose analysis report (quiz_question_analysis) is checked in.
pm_has_question_analysis() {
  [[ -f "$(pm_root)/$1/tools/analyze_questions.dart" ]]
}

# Packages whose Drift databases keep one schema dump per version (ADR 0004).
pm_has_drift_schemas() {
  [[ -d "$(pm_root)/$1/drift_schemas" ]]
}

# Git pathspecs of the checked-in generated output owned by the given package.
pm_generated_paths() {
  if [[ "$1" == services/api/client/dart ]]; then
    echo ":(glob)services/api/gen/**"
    echo ":(glob)$1/lib/gen/**"
  fi
  if pm_has_build_runner "$1"; then
    echo ":(glob)$1/lib/**/*.g.dart"
    echo ":(glob)$1/lib/gen/*.gen.dart"
  fi
  if pm_has_drift_schemas "$1"; then
    echo ":(glob)$1/drift_schemas/**"
    echo ":(glob)$1/lib/**/*.steps.dart"
    echo ":(glob)$1/test/drift/*/generated/**"
  fi
  if pm_has_l10n "$1"; then
    echo ":(glob)$1/lib/l10n/app_localizations*.dart"
  fi
  if pm_has_question_compiler "$1"; then
    echo ":(glob)$1/assets/*_json/**"
  fi
  if pm_has_question_analysis "$1"; then
    echo ":(glob)$1/analysis/*/report.md"
  fi
}

# Fails if a package of the repository is not in the workspace.
pm_check_package_list() {
  local pubspec failed=0
  while IFS= read -r pubspec; do
    if [[ "$pubspec" != pubspec.yaml && -f "$(pm_root)/$pubspec" ]] &&
      ! pm_list_contains "${pubspec%/pubspec.yaml}" "${PM_ALL_PACKAGES[*]}"; then
      echo "$pubspec is not in the workspace (root pubspec.yaml)." >&2
      failed=1
    fi
  done < <(
    git -C "$(pm_root)" ls-files --cached --others --exclude-standard -- \
      ':(glob)**/pubspec.yaml'
  )
  return "$failed"
}

# Fails if a package under packages/ depends on one it must not:
#   - shared packages (quiz_*, ui_kit) may not use a product's (see pm_product_of);
#   - one product's packages may not use another product's;
#   - generic packages (ui_kit, dart_kit, flutter_kit, *_test_kit) may not use
#     any package of this repository, except that ui_kit may build on the
#     utility kits (see pm_is_allowed_generic_dependency);
#   - only repositories use the quiz database client, and the composition
#     root that opens it for them (see pm_may_use_database).
# Imports need no check of their own: the depend_on_referenced_packages lint
# rejects an import that pubspec.yaml does not declare.
pm_check_boundaries() {
  local package dependency name product dependency_product failed=0
  for package in "${PM_ALL_PACKAGES[@]}"; do
    [[ "$package" == packages/* || "$package" == apps/* ]] || continue
    name="${package##*/}"
    product="$(pm_product_of "$name")"
    for dependency in $(pm_direct_dependencies "$package"); do
      if pm_is_generic_package "$name"; then
        pm_is_allowed_generic_dependency "$name" "${dependency##*/}" && continue
        echo "$name must not depend on $dependency (see ADR 0006)." >&2
        failed=1
        continue
      fi
      if [[ "${dependency##*/}" == quiz_database ]] &&
        ! pm_may_use_database "$package"; then
        echo "$package must not depend on quiz_database: only repositories do (see ADR 0011)." >&2
        failed=1
      fi
      dependency_product="$(pm_product_of "${dependency##*/}")"
      if [[ -n "$dependency_product" && "$dependency_product" != "$product" ]]; then
        echo "$package must not depend on $dependency (see ADR 0005)." >&2
        failed=1
      fi
    done
  done
  return "$failed"
}

# Whether a package may depend on quiz_database, the data client of the
# user's data: the repositories, quiz_search, which only opens its own file
# with openDatabaseFile(), and quiz_app, whose composition root opens the
# database for them (ADR 0011). In quiz_app only lib/src/app/ may import it
# (see pm_check_database_imports).
pm_may_use_database() {
  case "$1" in
    packages/repositories/* | packages/quiz_search | packages/quiz_app) return 0 ;;
  esac
  return 1
}

# Fails when a file of quiz_app outside its composition root imports the quiz
# database: features reach the user's data through repositories (ADR 0011).
pm_check_database_imports() {
  local root file failed=0
  root="$(pm_root)"
  while IFS= read -r file; do
    [[ -n "$file" ]] || continue
    echo "$file must not import quiz_database: only lib/src/app/ opens it (see ADR 0011)." >&2
    failed=1
  done < <(cd "$root" && grep -rl "package:quiz_database/" packages/quiz_app/lib packages/quiz_app/test 2>/dev/null | grep -v '^packages/quiz_app/lib/src/app/')
  return "$failed"
}

# The product a package belongs to (pm or scs), or nothing for a shared one.
# Product packages carry the product's prefix, except question banks, which are
# named after their exam.
# Third-party packages that one workspace package re-exports, so no other
# package lists them: "dependency:the only package that may".
readonly PM_REEXPORTED_DEPENDENCIES=(
  flutter_markdown_plus:packages/flutter_kit
)

# Fails when a package other than the re-exporting one lists a re-exported
# dependency in its pubspec.yaml.
pm_check_reexported_dependencies() {
  local root entry dependency owner package failed=0
  root="$(pm_root)"
  for entry in "${PM_REEXPORTED_DEPENDENCIES[@]}"; do
    dependency="${entry%%:*}"
    owner="${entry#*:}"
    for package in "${PM_ALL_PACKAGES[@]}"; do
      [[ "$package" == "$owner" ]] && continue
      if grep -qE "^[[:space:]]+$dependency:" "$root/$package/pubspec.yaml"; then
        echo "$package must not depend on $dependency; import it through ${owner##*/}." >&2
        failed=1
      fi
    done
  done
  return "$failed"
}

pm_product_of() {
  case "$1" in
    pm_* | transporte_mercancias_questions_bank) echo pm ;;
    scs_*) echo scs ;;
  esac
}

# Every web runner must ship the same Drift runtime files, so a Drift upgrade
# can't miss an app.
pm_check_web_runtime() {
  local root file app reference failed=0
  root="$(pm_root)"
  for file in sqlite3.wasm drift_worker.js; do
    reference=""
    for app in "$root"/apps/*/web; do
      [[ -d "$app" ]] || continue
      if [[ ! -f "$app/$file" ]]; then
        echo "${app#"$root"/}/$file is missing." >&2
        failed=1
      elif [[ -z "$reference" ]]; then
        reference="$app/$file"
      elif ! cmp -s "$reference" "$app/$file"; then
        echo "${app#"$root"/}/$file differs from ${reference#"$root"/}." >&2
        failed=1
      fi
    done
  done
  return "$failed"
}

# Packages that know nothing about quizzes, so they depend on no package here.
pm_is_generic_package() {
  case "$1" in
    ui_kit | dart_kit | flutter_kit | *_test_kit) return 0 ;;
    *) return 1 ;;
  esac
}

# True if generic package $1 may depend on package $2 of this repository: ui_kit
# may use the utility kits, which know nothing about quizzes either (ADR 0006).
pm_is_allowed_generic_dependency() {
  case "$1:$2" in
    ui_kit:dart_kit | ui_kit:flutter_kit) return 0 ;;
    *) return 1 ;;
  esac
}

# Prints the canonical package name for user input such as "./apps/pm_app/",
# "pm_app" or "quiz_persistence", or fails if it isn't a known package.
pm_normalize_package() {
  local input="${1#./}"
  input="${input%/}"
  local package
  for package in "${PM_ALL_PACKAGES[@]}"; do
    if [[ "$input" == "$package" || "$input" == "${package##*/}" ]]; then
      echo "$package"
      return 0
    fi
  done
  echo "Unknown package: $1 (expected one of: ${PM_ALL_PACKAGES[*]})" >&2
  return 1
}

# True if the space-separated list $2 contains $1.
pm_list_contains() {
  case " $2 " in
    *" $1 "*) return 0 ;;
    *) return 1 ;;
  esac
}

# Expands a space-separated package list with all dependents and prints it in
# canonical order.
pm_expand_with_dependents() {
  local selected="$1"
  local package dependent
  for package in $1; do
    for dependent in $(pm_dependents "$package"); do
      if ! pm_list_contains "$dependent" "$selected"; then
        selected="$selected $dependent"
      fi
    done
  done
  pm_canonical_order "$selected"
}

# Prints the packages of a space-separated list in canonical order.
pm_canonical_order() {
  local ordered="" package
  for package in "${PM_ALL_PACKAGES[@]}"; do
    if pm_list_contains "$package" "$1"; then
      ordered="${ordered:+$ordered }$package"
    fi
  done
  echo "$ordered"
}
