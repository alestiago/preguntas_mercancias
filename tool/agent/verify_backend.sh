#!/usr/bin/env bash
# ./tool/agent/verify_backend.sh   Run the same backend checks as the repository gate.
set -euo pipefail
cd "$(dirname "$0")/../.."
exec fvm exec ./tool/verify.sh --only backend "$@"
