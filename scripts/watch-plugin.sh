#!/usr/bin/env bash
# Live development loop.
#
# Runs Vencord's incremental build in --watch mode and continuously mirrors
# edits from this repo into the Vencord checkout. Because the mirror only
# copies files whose content actually changed, Vencord's watcher rebuilds
# only when you change a plugin source file.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/vencord-env.sh
source "$SCRIPT_DIR/vencord-env.sh"

if [ ! -d "$VENCORD_DIR/.git" ]; then
    log "No Vencord checkout at $VENCORD_DIR. Run scripts/setup-dev-env.sh first."
    exit 1
fi

SYNC_INTERVAL="${SYNC_INTERVAL:-2}"

sync_plugin || true

log "Starting Vencord watch build (rebuilds on plugin changes)"
(cd "$VENCORD_DIR" && pnpm watch) &
WATCH_PID=$!
trap 'kill "$WATCH_PID" 2>/dev/null || true' EXIT INT TERM

log "Mirroring plugin edits every ${SYNC_INTERVAL}s (Ctrl-C to stop)"
while kill -0 "$WATCH_PID" 2>/dev/null; do
    if sync_plugin; then
        log "Synced plugin changes into Vencord"
    fi
    sleep "$SYNC_INTERVAL"
done
