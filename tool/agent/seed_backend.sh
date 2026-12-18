#!/usr/bin/env bash
# ./tool/agent/seed_backend.sh [--scenario device-limit|active-premium|expired-premium|refunded-purchase|recovery|all]
set -euo pipefail
cd "$(dirname "$0")/../.."
exec python3 tool/backend/services.py seed "$@"
