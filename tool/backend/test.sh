#!/usr/bin/env bash
# Called under the isolated Firebase emulators. Serialize the suites to avoid
# concurrent collection reads by competing Firestore integration tests.
set -euo pipefail
export FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099
export FIRESTORE_EMULATOR_HOST=127.0.0.1:8180
pnpm --workspace-concurrency=1 -r run test
