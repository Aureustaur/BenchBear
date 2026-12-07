#!/usr/bin/env bash
# User workspace bootstrapper for system-installed BenchBear (.deb / .rpm / Arch)
set -euo pipefail

SHARE_DIR="/usr/share/benchbear"
WORKSPACE="${BENCHBEAR_HOME:-$HOME/.local/share/benchbear/workspace}"
VER_FILE="$SHARE_DIR/.version"
USER_VER_FILE="$WORKSPACE/.version"

mkdir -p "$WORKSPACE/docs" "$WORKSPACE/projects" "$WORKSPACE/inventory" "$WORKSPACE/data"

sync_runtime_files() {
    cp -f "$SHARE_DIR/wiki.sh" \
          "$SHARE_DIR/wiki_server.py" \
          "$SHARE_DIR/wiki_config.py" \
          "$SHARE_DIR/sync_api.py" \
          "$SHARE_DIR/make_wiki.py" \
          "$SHARE_DIR/build_wiki.py" \
          "$SHARE_DIR/rebuild_accurate_docs.py" \
          "$SHARE_DIR/inspect_projects.py" \
          "$SHARE_DIR/config.example.toml" \
          "$SHARE_DIR/mkdocs.example.yml" \
          "$WORKSPACE/"
    chmod +x "$WORKSPACE/wiki.sh"
    cp -rf "$SHARE_DIR/configs" "$WORKSPACE/"
    cp -f "$SHARE_DIR/docs/benchbear-icon.png" \
          "$SHARE_DIR/docs/extra.css" \
          "$SHARE_DIR/docs/extra.js" \
          "$SHARE_DIR/docs/index.md" \
          "$SHARE_DIR/docs/inventory-hub.md" \
          "$SHARE_DIR/docs/settings.md" \
          "$WORKSPACE/docs/"
    [[ -f "$VER_FILE" ]] && cp -f "$VER_FILE" "$USER_VER_FILE"
}

if [[ ! -f "$USER_VER_FILE" ]] || [[ -f "$VER_FILE" && "$(cat "$VER_FILE")" != "$(cat "$USER_VER_FILE")" ]]; then
    sync_runtime_files
fi

# Seed starter inventory and sample projects only if empty so user data is never overwritten
if [[ -z "$(ls -A "$WORKSPACE/inventory" 2>/dev/null)" ]] && [[ -d "$SHARE_DIR/inventory" ]]; then
    cp -rn "$SHARE_DIR/inventory/." "$WORKSPACE/inventory/"
fi
if [[ -z "$(ls -A "$WORKSPACE/projects" 2>/dev/null)" ]] && [[ -d "$SHARE_DIR/projects" ]]; then
    cp -rn "$SHARE_DIR/projects/." "$WORKSPACE/projects/"
fi
if [[ ! -f "$WORKSPACE/docs/demo-project.md" ]] && [[ -f "$SHARE_DIR/docs/demo-project.md" ]]; then
    cp -f "$SHARE_DIR/docs/demo-project.md" "$WORKSPACE/docs/demo-project.md"
fi

export RUST_BIN="${RUST_BIN:-/usr/bin/benchbear}"
cd "$WORKSPACE"
exec "$WORKSPACE/wiki.sh" "$@"
