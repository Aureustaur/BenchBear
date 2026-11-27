# BenchBear Status

## Implemented Components
- **Rust Engine (`src/`)**: `benchbear` CLI, Axum REST API & embedded SPA (`src/web.rs`, `src/ui_page.html`), SQLite persistence (`src/db.rs`), ISO Code 128 + QR + Vector PDF label generator (`src/barcodes/`), `zbarimg` + `rqrr` decoder (`src/barcodes/decode.rs`), snapshot/Markdown exporter (`src/export.rs`), and stdio MCP server (`src/mcp.rs`).
- **Unified Wiki Integration**: `wiki_config.py`, `make_wiki.py`, `wiki_server.py`, `wiki.sh`, `docs/index.md`, `docs/inventory-hub.md`, and `mcp/server.py`.
- **Kodiak Backport Script**: `scripts/sync_to_kodiak.sh` to copy the inventory/barcode engine back into Kodiak's `ProjectsWiki/` cleanly while preserving Kodiak's docs and `~/.config/kodiak/wiki.toml`.
