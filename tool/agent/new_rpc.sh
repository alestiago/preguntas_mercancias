#!/usr/bin/env bash
# ./tool/agent/new_rpc.sh accounts UpdateProfile   Scaffold a protected unary RPC.
set -euo pipefail
cd "$(dirname "$0")/../.."
exec fvm exec python3 -B tool/agent/new_rpc.py "$@"
