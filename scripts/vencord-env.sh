#!/usr/bin/env bash
# Shared configuration + helpers for building the FakeDeafen userplugin
# inside a Vencord checkout. Source this file from other scripts.
#
# A Vencord userplugin cannot be built on its own: it depends on Vencord's
# path aliases (@utils, @webpack, @api, @components) and its build pipeline.
# We therefore clone Vencord next to this repo and mirror the plugin sources
# into `src/userplugins/fakeDeafen`, then use Vencord's own tooling.

set -euo pipefail

# Directory of the plugin repository (parent of this scripts/ folder).
PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Where the Vencord checkout lives. Override with VENCORD_DIR if desired.
VENCORD_DIR="${VENCORD_DIR:-$HOME/Vencord}"

# Vencord source. Pinned to a release tag for reproducible builds; override
# VENCORD_REF (tag, branch or commit) to track a different Vencord version.
VENCORD_REPO="${VENCORD_REPO:-https://github.com/Vendicated/Vencord.git}"
VENCORD_REF="${VENCORD_REF:-v1.15.3}"

# Folder name Vencord expects for this plugin (camelCase, see README).
PLUGIN_NAME="fakeDeafen"
PLUGIN_DEST="$VENCORD_DIR/src/userplugins/$PLUGIN_NAME"

log() { printf '\033[1;36m[fakeDeafen]\033[0m %s\n' "$*"; }

# List the plugin's tracked TypeScript sources (relative to PLUGIN_DIR).
plugin_sources() {
    if git -C "$PLUGIN_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        git -C "$PLUGIN_DIR" ls-files '*.ts' '*.tsx'
    else
        (cd "$PLUGIN_DIR" && find . -maxdepth 1 -type f \( -name '*.ts' -o -name '*.tsx' \) -printf '%P\n')
    fi
}

# Mirror the plugin sources into the Vencord checkout. Only copies files whose
# content changed (so Vencord's watcher does not rebuild needlessly) and prunes
# stale files that were removed from the repo.
sync_plugin() {
    mkdir -p "$PLUGIN_DEST"

    local changed=0
    local -a wanted=()
    local rel src dst
    while IFS= read -r rel; do
        [ -n "$rel" ] || continue
        wanted+=("$rel")
        src="$PLUGIN_DIR/$rel"
        dst="$PLUGIN_DEST/$rel"
        mkdir -p "$(dirname "$dst")"
        if [ ! -f "$dst" ] || ! cmp -s "$src" "$dst"; then
            cp "$src" "$dst"
            changed=1
        fi
    done < <(plugin_sources)

    # Prune files in the destination that are no longer part of the plugin.
    local existing
    while IFS= read -r existing; do
        rel="${existing#"$PLUGIN_DEST"/}"
        local keep=0
        for w in "${wanted[@]}"; do
            [ "$w" = "$rel" ] && { keep=1; break; }
        done
        if [ "$keep" -eq 0 ]; then
            rm -f "$existing"
            changed=1
        fi
    done < <(find "$PLUGIN_DEST" -type f \( -name '*.ts' -o -name '*.tsx' \) 2>/dev/null)

    return $((changed == 0))
}

# Ensure a Vencord checkout exists at VENCORD_DIR on the requested ref.
ensure_vencord() {
    if [ ! -d "$VENCORD_DIR/.git" ]; then
        log "Cloning Vencord ($VENCORD_REF) into $VENCORD_DIR"
        git clone --depth 1 --branch "$VENCORD_REF" "$VENCORD_REPO" "$VENCORD_DIR"
    else
        log "Vencord checkout found at $VENCORD_DIR"
        if ! git -C "$VENCORD_DIR" rev-parse --verify --quiet "$VENCORD_REF^{commit}" >/dev/null 2>&1; then
            git -C "$VENCORD_DIR" fetch --depth 1 origin "$VENCORD_REF" || true
        fi
        git -C "$VENCORD_DIR" checkout -q "$VENCORD_REF" 2>/dev/null || true
    fi
}
