#!/usr/bin/env bash
# Launch the locally built Switchblade with the Simplified Chinese interface.
# Extra arguments are forwarded to the app (e.g. --demo --mode settings).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export SWITCHBLADE_LANG="${SWITCHBLADE_LANG:-zh-CN}"
# Unsigned local builds are expected here; keep the bundled runner from refusing them.
export SWITCHBLADE_ALLOW_UNSIGNED_RUN="${SWITCHBLADE_ALLOW_UNSIGNED_RUN:-1}"
exec "$ROOT/scripts/run.sh" --lang zh-CN "$@"
