#!/usr/bin/env bash
#
# Regenerates checked-in generated code.
#
#   fvm exec ./tool/regen.sh                 # every generator
#   fvm exec ./tool/regen.sh pm_app          # only the generators owned by pm_app
#
# Run it after editing a generator source, or to resolve a merge conflict in a
# generated file: accept either side of the conflict, then regenerate. Packages
# must already be resolved (run ./tool/bootstrap.sh in a fresh checkout).

set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly repository_root
# shellcheck source=tool/packages.sh
source "$repository_root/tool/packages.sh"

selected=""
if [[ $# -eq 0 ]]; then
  selected="${PM_ALL_PACKAGES[*]}"
else
  for argument in "$@"; do
    selected="$selected $(pm_normalize_package "$argument")"
  done
fi

for package in $(pm_canonical_order "$selected"); do
  if pm_has_build_runner "$package"; then
    echo "==> Running build_runner ($package)"
    (cd "$repository_root/$package" && dart run build_runner build)
  fi
  if pm_has_l10n "$package"; then
    echo "==> Generating localizations ($package)"
    (cd "$repository_root/$package" && flutter gen-l10n)
  fi
  if pm_has_question_compiler "$package"; then
    echo "==> Compiling question assets ($package)"
    (cd "$repository_root/$package" && dart run tools/compile_question_assets.dart)
  fi
done
