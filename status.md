# BenchBear Status

**Current release:** 1.8.0 (2026-12-08). See [CHANGELOG.md](CHANGELOG.md) and [release-notes/v1.8.0.md](release-notes/v1.8.0.md).

## Components
- **Rust engine (`src/`)**: `benchbear` CLI, Axum REST API and Inventory Hub web app, SQLite persistence, Code 128 / QR / vector PDF labels, `zbarimg` + Rust QR decoding, snapshot and Markdown export, MCP server.
- **Wiki**: `wiki_config.py`, `make_wiki.py`, `wiki_server.py`, `wiki.sh`, `sync_api.py`, `docs/index.md`, `docs/inventory-hub.md`.
- **Kodiak**: `scripts/sync_to_kodiak.sh` copies the inventory engine into Kodiak's ProjectsWiki.

## Next
See the Roadmap section of [README.md](README.md#roadmap).
