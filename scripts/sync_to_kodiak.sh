#!/usr/bin/env bash
# Syncs the standalone Rust inventory, locations, suppliers, costs, barcode, and
# thermal label engine back into Kodiak's BenchBear/ directory.
set -euo pipefail

SRC_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DRY_RUN=0

if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=1
    shift
fi

TARGET="${1:-}"
if [[ -z "$TARGET" ]]; then
    echo "Usage: $0 [--dry-run] /path/to/Kodiak/BenchBear"
    exit 1
fi

FILES=(
    "Cargo.toml"
    "Cargo.lock"
    "config.example.toml"
    "mkdocs.example.yml"
    "wiki_server.py"
    "make_wiki.py"
    "sync_api.py"
    "wiki_pdf.py"
    "build_wiki.py"
    "inspect_projects.py"
    "rebuild_accurate_docs.py"
    "wiki.sh"
    "wiki_config.py"
    "app/wiki_app.py"
    "mcp/server.py"
    "mcp/README.md"
    "docs/index.md"
    "docs/inventory-hub.md"
    "docs/settings.md"
    "docs/benchbear-icon.png"
    "docs/extra.css"
    "docs/extra.js"
)

DIRS=(
    "src"
)

echo ":: Syncing BenchBear inventory engine -> $TARGET (dry_run=$DRY_RUN)"

if [[ "$DRY_RUN" -eq 1 ]]; then
    for f in "${FILES[@]}"; do
        if [[ -e "$SRC_ROOT/$f" ]]; then
            echo "  [FILE] $f -> $TARGET/$f"
        fi
    done
    for d in "${DIRS[@]}"; do
        echo "  [DIR]  $d/ -> $TARGET/$d/"
    done
    echo ":: Dry run complete. Note: target docs/ project pages, projects_inventory.json, and ~/.config/kodiak/wiki.toml are preserved."
    exit 0
fi

mkdir -p "$TARGET/app" "$TARGET/mcp" "$TARGET/docs" "$TARGET/src"

for f in "${FILES[@]}"; do
    if [[ -e "$SRC_ROOT/$f" ]]; then
        mkdir -p "$TARGET/$(dirname "$f")"
        cp -a "$SRC_ROOT/$f" "$TARGET/$f"
        echo "  copied $f"
    fi
done

# Keep Kodiak's data and workspace locations, not the standalone defaults.
if [[ -f "$TARGET/wiki_config.py" ]]; then
    python3 - "$TARGET/wiki_config.py" <<'PY'
import sys
p = sys.argv[1]
txt = open(p, "r", encoding="utf-8").read()
txt = txt.replace('base / "benchbear" / "workspace"', 'base / "kodiak" / "benchbear-workspace"')
txt = txt.replace('~/.local/share/benchbear/workspace', '~/.local/share/kodiak/benchbear-workspace')
txt = txt.replace('base / "benchbear" / "data"', 'base / "kodiak" / "benchbear-data"')
txt = txt.replace('~/.local/share/benchbear/data', '~/.local/share/kodiak/benchbear-data')
open(p, "w", encoding="utf-8").write(txt)
PY
    echo "  adjusted wiki_config.py for Kodiak paths"
fi

for d in "${DIRS[@]}"; do
    rm -rf "$TARGET/$d"
    cp -a "$SRC_ROOT/$d" "$TARGET/$d"
    echo "  copied $d/"
done

# Ensure index.md has the Parts & Barcodes button if missing
TARGET_INDEX="$TARGET/docs/index.md"
if [[ -f "$TARGET_INDEX" ]] && ! grep -q "inventory-hub/" "$TARGET_INDEX"; then
    python3 -c '
p = "'"$TARGET_INDEX"'"
txt = open(p, "r", encoding="utf-8").read()
needle = "<button type=\"button\" id=\"random-peek-btn\""
btn = "<a href=\"inventory-hub/\" class=\"explorer-btn explorer-btn--ghost\" title=\"Open Inventory, Locations, Suppliers, Costs &amp; Barcode Labels\">Parts &amp; Barcodes</a>\n\n      "
if needle in txt:
    txt = txt.replace(needle, btn + needle, 1)
    open(p, "w", encoding="utf-8").write(txt)
    print("  patched docs/index.md toolbar")
'
fi

echo ":: Done! Next inside Kodiak ProjectsWiki:"
echo "   cd \"$TARGET\" && cargo build --release && ./wiki.sh sync"
