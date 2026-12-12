#!/usr/bin/env bash
# ==============================================================================
# BenchBear Local Dev Auto-Sync & Live Reload Controller
#
# Keeps the live local BenchBear service (benchbear.service) and the local
# Kodiak/BenchBear directory in sync with edits made in this repository.
#
# Usage:
#   ./scripts/dev_sync.sh             Sync changed files, rebuild/restart if needed
#   ./scripts/dev_sync.sh --force     Force sync, debug build, and service restart
#   ./scripts/dev_sync.sh --install   Install systemd user drop-in + path watcher
#   ./scripts/dev_sync.sh --uninstall Revert systemd service back to packaged install
#   ./scripts/dev_sync.sh --status    Show dev-sync and service status
#
# The debug build goes to BENCHBEAR_DEV_TARGET_DIR (default
# ~/.cache/benchbear-dev-target) so this repo's target/ never fills with debug
# artifacts. target/debug/benchbear is a link to that build, because the service
# drop-in runs it from there.
# ==============================================================================
set -euo pipefail

SRC_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KODIAK_BB="${KODIAK_BB:-$HOME/Nextcloud/Projects/Kodiak/BenchBear}"
LIVE_WS="${LIVE_WS:-$HOME/.local/share/kodiak/benchbear-workspace}"

SYSTEMD_DIR="$HOME/.config/systemd/user"
DROPIN_DIR="$SYSTEMD_DIR/benchbear.service.d"
DROPIN_FILE="$DROPIN_DIR/dev-live.conf"
SYNC_SVC="$SYSTEMD_DIR/benchbear-dev-sync.service"
SYNC_PATH="$SYSTEMD_DIR/benchbear-dev-sync.path"

LOCK_FILE="/tmp/benchbear-dev-sync.lock"
RUST_HASH_FILE="/tmp/benchbear-dev-sync.rust.sha256"
PY_HASH_FILE="/tmp/benchbear-dev-sync.py.sha256"

copy_if_changed() {
    local src="$1"
    local dst="$2"
    [[ -f "$src" ]] || return 0
    if [[ -f "$dst" ]] && cmp -s "$src" "$dst"; then
        return 0
    fi
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
    echo ":: [dev-sync] updated $dst"
}

compute_rust_hash() {
    (
        cd "$SRC_ROOT"
        # NUL-separated so names with spaces ("conflicted copy" files) hash correctly; a failure
        # from sha256sum must not abort the sync, so xargs gets -r and the step tolerates no input.
        {
            [[ -f Cargo.toml ]] && printf '%s\0' Cargo.toml || true
            [[ -f Cargo.lock ]] && printf '%s\0' Cargo.lock || true
            find src -type f -name '*.rs' -print0
        } | sort -z | xargs -0 -r sha256sum 2>/dev/null | sha256sum | awk '{print $1}'
    )
}

compute_py_hash() {
    (
        cd "$SRC_ROOT"
        {
            [[ -f wiki.sh ]] && printf '%s\0' wiki.sh || true
            for f in *.py; do
                [[ -f "$f" ]] && printf '%s\0' "$f" || true
            done
        } | sort -z | xargs -0 -r sha256sum 2>/dev/null | sha256sum | awk '{print $1}'
    )
}

sync_files() {
    local force="${1:-0}"

    # 1. Sync static docs assets into the live Kodiak MkDocs workspace
    if [[ -d "$LIVE_WS" ]]; then
        for name in extra.js extra.css inventory-hub.md index.md settings.md benchbear-icon.png; do
            copy_if_changed "$SRC_ROOT/docs/$name" "$LIVE_WS/docs/$name"
        done
    fi

    # 2. Sync engine & UI files into local Kodiak/BenchBear (preserving wiki_config.py)
    if [[ -d "$KODIAK_BB" ]]; then
        for rel in Cargo.toml Cargo.lock mkdocs.example.yml make_wiki.py docs/extra.js docs/extra.css docs/index.md docs/inventory-hub.md docs/settings.md docs/benchbear-icon.png; do
            copy_if_changed "$SRC_ROOT/$rel" "$KODIAK_BB/$rel"
        done

        # Mirror src/ files into Kodiak/BenchBear/src/
        while IFS= read -r -d '' src_file; do
            local rel="${src_file#"$SRC_ROOT/"}"
            copy_if_changed "$src_file" "$KODIAK_BB/$rel"
        done < <(find "$SRC_ROOT/src" -type f -print0)

        # Remove stale files in Kodiak/BenchBear/src/ that were removed in BenchBear/src/
        if [[ -d "$KODIAK_BB/src" ]]; then
            while IFS= read -r -d '' dst_file; do
                local rel="${dst_file#"$KODIAK_BB/"}"
                if [[ ! -f "$SRC_ROOT/$rel" ]]; then
                    rm -f "$dst_file"
                    echo ":: [dev-sync] removed stale $dst_file"
                fi
            done < <(find "$KODIAK_BB/src" -type f -print0)
        fi
    fi

    # 3. Check if Rust rebuild or service restart is needed
    local new_rust_hash old_rust_hash new_py_hash old_py_hash
    new_rust_hash="$(compute_rust_hash)"
    old_rust_hash="$(cat "$RUST_HASH_FILE" 2>/dev/null || true)"
    new_py_hash="$(compute_py_hash)"
    old_py_hash="$(cat "$PY_HASH_FILE" 2>/dev/null || true)"

    local need_restart=0
    if [[ "$force" -eq 1 ]] || [[ ! -x "$SRC_ROOT/target/debug/benchbear" ]] || [[ "$new_rust_hash" != "$old_rust_hash" ]]; then
        # Build outside the repo so target/ does not refill with debug artifacts, then
        # link the binary into place: the service drop-in runs target/debug/benchbear.
        local dev_target="${BENCHBEAR_DEV_TARGET_DIR:-$HOME/.cache/benchbear-dev-target}"
        echo ":: [dev-sync] building debug binary (CARGO_TARGET_DIR=$dev_target)..."
        (cd "$SRC_ROOT" && CARGO_TARGET_DIR="$dev_target" cargo build)
        mkdir -p "$SRC_ROOT/target/debug"
        ln -sfn "$dev_target/debug/benchbear" "$SRC_ROOT/target/debug/benchbear"
        printf '%s\n' "$new_rust_hash" > "$RUST_HASH_FILE"
        need_restart=1
    fi

    if [[ "$new_py_hash" != "$old_py_hash" ]]; then
        printf '%s\n' "$new_py_hash" > "$PY_HASH_FILE"
        need_restart=1
    fi

    if [[ "$need_restart" -eq 1 ]]; then
        if systemctl --user list-unit-files benchbear.service >/dev/null 2>&1; then
            echo ":: [dev-sync] restarting benchbear.service..."
            systemctl --user restart benchbear.service
        fi
    else
        echo ":: [dev-sync] live UI/docs synced (no rebuild/restart needed)."
    fi
}

run_locked_sync() {
    local force="${1:-0}"
    exec 9>"$LOCK_FILE"
    flock -w 60 9
    sync_files "$force"
}

install_dev_sync() {
    mkdir -p "$DROPIN_DIR" "$SYSTEMD_DIR"

    cat > "$DROPIN_FILE" <<EOF
[Service]
WorkingDirectory=$SRC_ROOT
Environment="BENCHBEAR_WORKSPACE=$LIVE_WS"
Environment="BENCHBEAR_UI_HTML=$SRC_ROOT/src/ui_page.html"
Environment="RUST_BIN=$SRC_ROOT/target/debug/benchbear"
ExecStart=
ExecStart=$SRC_ROOT/wiki.sh daemon
EOF

    cat > "$SYNC_SVC" <<EOF
[Unit]
Description=BenchBear Local Dev Auto-Sync

[Service]
Type=oneshot
ExecStart=$SRC_ROOT/scripts/dev_sync.sh
EOF

    {
        cat <<EOF
[Unit]
Description=Watch BenchBear repo for live dev sync

[Path]
EOF
        find "$SRC_ROOT/src" -type f | sort | while IFS= read -r f; do
            echo "PathModified=$f"
        done
        for rel in Cargo.toml Cargo.lock docs/extra.js docs/extra.css docs/inventory-hub.md docs/settings.md wiki.sh wiki_config.py wiki_server.py make_wiki.py sync_api.py; do
            if [[ -f "$SRC_ROOT/$rel" ]]; then
                echo "PathModified=$SRC_ROOT/$rel"
            fi
        done
        find "$SRC_ROOT/src" -type d | sort | while IFS= read -r d; do
            echo "PathChanged=$d"
        done
        cat <<EOF

[Install]
WantedBy=default.target
EOF
    } > "$SYNC_PATH"

    systemctl --user daemon-reload
    systemctl --user enable --now benchbear-dev-sync.path
    run_locked_sync 1
    echo ":: [dev-sync] installed and active."
}

uninstall_dev_sync() {
    systemctl --user disable --now benchbear-dev-sync.path 2>/dev/null || true
    rm -f "$DROPIN_FILE" "$SYNC_PATH" "$SYNC_SVC"
    rmdir "$DROPIN_DIR" 2>/dev/null || true
    systemctl --user daemon-reload
    systemctl --user restart benchbear.service 2>/dev/null || true
    echo ":: [dev-sync] uninstalled; benchbear.service reverted to packaged install."
}

show_status() {
    echo "=== benchbear.service ==="
    systemctl --user status benchbear.service --no-pager || true
    echo ""
    echo "=== benchbear-dev-sync.path ==="
    systemctl --user status benchbear-dev-sync.path --no-pager || true
    echo ""
    if [[ -f "$DROPIN_FILE" ]]; then
        echo "=== Active drop-in ($DROPIN_FILE) ==="
        cat "$DROPIN_FILE"
    else
        echo "Drop-in not installed ($DROPIN_FILE missing)."
    fi
}

case "${1:-}" in
    --install)
        install_dev_sync
        ;;
    --uninstall)
        uninstall_dev_sync
        ;;
    --status)
        show_status
        ;;
    --force)
        run_locked_sync 1
        ;;
    "")
        run_locked_sync 0
        ;;
    *)
        echo "Usage: $0 [--force | --install | --uninstall | --status]"
        exit 1
        ;;
esac
