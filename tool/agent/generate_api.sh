#!/usr/bin/env bash
# ./tool/agent/generate_api.sh [--check]   Regenerate TypeScript and Dart, or check only.
set -euo pipefail
cd "$(dirname "$0")/../.."
exec fvm exec python3 tool/backend/generate.py "$@"
