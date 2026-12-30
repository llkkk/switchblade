#!/usr/bin/env bash
# Re-apply a local ad-hoc signature to the built Switchblade.app and verify the bundle seal.
# Used after scripts/build.sh --unsigned, because the linker-signed binary alone leaves the
# bundle without sealed resources and codesign --verify --deep --strict rejects it.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="${1:-$ROOT/.build/Switchblade.app}"
if [ ! -d "$APP" ]; then
  echo "adhoc-sign-local.sh: $APP not built yet; run ./scripts/build.sh --unsigned first" >&2
  exit 1
fi
codesign --force --deep --sign - --identifier com.anomaly.switchblade.dev --timestamp=none "$APP"
codesign --verify --deep --strict --verbose=2 "$APP"
