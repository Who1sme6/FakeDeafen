#!/usr/bin/env bash
# Sync the latest plugin sources into the Vencord checkout and build once.
# Run this after editing the plugin to produce an updated dist/ bundle.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/vencord-env.sh
source "$SCRIPT_DIR/vencord-env.sh"

if [ ! -d "$VENCORD_DIR/.git" ]; then
    log "No Vencord checkout at $VENCORD_DIR. Run scripts/setup-dev-env.sh first."
    exit 1
fi

sync_plugin || true
log "Building Vencord with the FakeDeafen plugin"
(cd "$VENCORD_DIR" && pnpm build)
log "Build complete. Output in $VENCORD_DIR/dist"
