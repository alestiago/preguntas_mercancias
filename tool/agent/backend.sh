#!/usr/bin/env bash
# ./tool/agent/backend.sh start [--stripe]|status|stop|logs   Local Firebase, API and admin.
# ./tool/agent/backend.sh checkout <bank>   Test purchase in the Stripe sandbox.
set -euo pipefail
cd "$(dirname "$0")/../.."
exec python3 tool/backend/services.py "$@"
