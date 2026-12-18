#!/usr/bin/env bash
# Called by tool/verify.sh after frozen install and binding verification.
set -euo pipefail
cd "$(dirname "$0")/../.."
export NEXT_TELEMETRY_DISABLED=1
python3 -B tool/backend/test_tools.py
pnpm --filter repasar-admin... run check
pnpm --filter repasar-api run check
python3 tool/backend/services.py test
pnpm --filter repasar-api run build
pnpm --filter repasar-admin run build
