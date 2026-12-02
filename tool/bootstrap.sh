#!/usr/bin/env bash
#
# Prepares a fresh clone or git worktree for development:
#   - installs the Flutter SDK pinned in .fvmrc (when FVM is available)
#   - resolves the workspace from its lockfile
#   - enables git rerere for this repository, so a conflict resolved once
#     during a rebase is replayed automatically next time
#
#   ./tool/bootstrap.sh
#
# Safe to rerun. Leaves tracked files untouched.

set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly repository_root

if command -v fvm >/dev/null 2>&1; then
  flutter_version="$(
    sed -n 's/.*"flutter"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
      "$repository_root/.fvmrc"
  )"
  echo "==> Installing Flutter $flutter_version with FVM"
  # Name the version and run outside the repository: a bare `fvm install` in it
  # also rewrites .fvmrc and .gitignore and adds .vscode/settings.json (#4).
  # `fvm flutter` still finds the version through .fvmrc.
  (cd "$HOME" && fvm install "$flutter_version" --setup --skip-pub-get)
  flutter_cmd=(fvm flutter)
else
  echo "==> FVM not found; using the Flutter on PATH ($(command -v flutter || echo 'none'))"
  flutter_cmd=(flutter)
fi

echo "==> Resolving the workspace from its lockfile"
(cd "$repository_root" && "${flutter_cmd[@]}" pub get --enforce-lockfile)

git -C "$repository_root" config rerere.enabled true

cat <<'NEXT'

Ready. Useful next steps:
  fvm exec ./tool/verify.sh --changed   # check what you changed
  fvm exec ./tool/verify.sh             # full gate (same as CI)
  gh issue list --label status:ready    # find a task to claim
NEXT
