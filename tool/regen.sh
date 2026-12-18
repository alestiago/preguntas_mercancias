#!/usr/bin/env bash
#
# Regenerates checked-in generated code.
#
#   fvm exec ./tool/regen.sh                 # every generator
#   fvm exec ./tool/regen.sh pm_app          # only the generators owned by pm_app
#
# Run it after editing a generator source, or to resolve a merge conflict in a
# generated file: accept either side of the conflict, then regenerate. Packages
# must already be resolved (run ./tool/bootstrap.sh in a fresh checkout). A
# failing build_runner is retried once with its cache cleared.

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
  if [[ "$package" == services/api/client/dart ]]; then
    echo "==> Generating API bindings"
    python3 "$repository_root/tool/backend/generate.py"
  fi
  if pm_has_build_runner "$package"; then
    echo "==> Running build_runner ($package)"
    if ! (cd "$repository_root/$package" && dart run build_runner build); then
      # Usually a stale cache, for example after renaming a file in a
      # dependency ("Tried to delete from package not in the build"). The cache
      # is disposable: clear it and try once more.
      echo "==> build_runner failed; clearing its cache and retrying"
      rm -rf "${repository_root:?}/${package:?}/.dart_tool/build" \
        "${repository_root:?}/.dart_tool/build"
      (cd "$repository_root/$package" && dart run build_runner build)
    fi
  fi
  if pm_has_drift_schemas "$package"; then
    # Dumps the schema of a new schemaVersion, and fails if the tables changed
    # without one. Migration helpers come with the second version; the test
    # helpers are generated for every version so that tests can use them now.
    echo "==> Dumping Drift schemas ($package)"
    (cd "$repository_root/$package" && dart run drift_dev make-migrations)
    for schema_directory in "$repository_root/$package"/drift_schemas/*/; do
      database="$(basename "$schema_directory")"
      echo "==> Generating Drift schema test helpers ($package, $database)"
      (cd "$repository_root/$package" &&
        dart run drift_dev schema generate --data-classes --companions \
          "drift_schemas/$database/" "test/drift/$database/generated/")
    done
  fi
  if pm_has_l10n "$package"; then
    echo "==> Generating localizations ($package)"
    (cd "$repository_root/$package" && flutter gen-l10n)
  fi
  if pm_has_question_compiler "$package"; then
    echo "==> Compiling question assets ($package)"
    (cd "$repository_root/$package" && dart run tools/compile_question_assets.dart)
  fi
  if pm_has_question_analysis "$package"; then
    # After compiling: the analysis reads the compiled JSON.
    echo "==> Analysing questions ($package)"
    (cd "$repository_root/$package" && dart run tools/analyze_questions.dart)
  fi
done
