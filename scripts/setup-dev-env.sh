#!/usr/bin/env bash
# One-shot, idempotent setup for the FakeDeafen development environment.
#
# Clones Vencord (pinned), installs its dependencies, mirrors this plugin into
# the Vencord checkout and runs a build to verify everything compiles.
#
# Safe to re-run: an existing Vencord checkout and node_modules are reused.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/vencord-env.sh
source "$SCRIPT_DIR/vencord-env.sh"

ensure_vencord

log "Installing Vencord dependencies with pnpm"
(cd "$VENCORD_DIR" && pnpm install --frozen-lockfile)

log "Mirroring plugin sources into $PLUGIN_DEST"
sync_plugin || true

log "Building Vencord with the FakeDeafen plugin"
(cd "$VENCORD_DIR" && pnpm build)

log "Setup complete."
log "Vencord:  $VENCORD_DIR"
log "Plugin:   $PLUGIN_DEST"
log "Rebuild after edits with: scripts/build-plugin.sh"
log "Live rebuild loop with:    scripts/watch-plugin.sh"
