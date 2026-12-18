#!/usr/bin/env bash
# ./tool/agent/backend.sh start|status|stop|logs   Local Firebase, API and admin.
set -euo pipefail
cd "$(dirname "$0")/../.."
exec python3 tool/backend/services.py "$@"
