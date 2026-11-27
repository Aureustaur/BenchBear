# Changelog

All notable changes to BenchBear are documented here. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-11-27

First stable release.

### Added
- `benchbear` Rust binary: Inventory Hub web app, REST API, label generator, barcode decoder, and MCP server in one executable.
- SQLite inventory (`data/inventory.db`) in cloud-sync-safe `DELETE` journal mode, with atomic `snapshot.json` export and an append-only `audit.jsonl`.
- Locations/bins with area, rack, drawer, `BIN:` barcodes, and per-bin valuation.
- Suppliers (eight seeded vendors), multiple supplier quotes per part, lead times, and a reorder sheet grouped by supplier.
- Unit costs, extended values, and valuation by category, location, and supplier.
- Project BOMs parsed from Markdown or created in the UI, with readiness, shortage costs, and all-or-nothing build deduction.
- Stock movement history with reason, note, cost, supplier, and project.
- Code 128 and QR label generation as 1:1 SVG, vector PDF, and print-ready HTML; presets `2x1`, `2.25x1.25`, `ql62x29`, `ql62x42`; combo, 1D-only, and 2D-only styles; batch PDFs.
- Barcode decoding via `zbarimg` with a built-in Rust QR fallback; resolution of SKUs, MPNs, supplier SKUs, and DigiKey/Mouser/LCSC bag barcodes.
- Scanner bar with Lookup, Check-In, Check-Out, Move to Bin, and Inspect Bin modes; USB scanner, camera (with server-side fallback), and image upload input.
- MCP server with 18 tools.
- `docs/inventory-hub.md`, a **Parts & Barcodes** toolbar button, and an **Inventory & Parts** navigation tab in the wiki.
- Markdown export of category tables plus `locations.md`, `suppliers.md`, and `valuation.md`.
- `scripts/sync_to_kodiak.sh` for bringing the inventory features into Kodiak's ProjectsWiki.
- GPL-3.0 license, `config.example.toml`, `mkdocs.example.yml`, and full README.

### Changed
- Separated from Kodiak as a standalone project and renamed **BenchBear**.
- Config lookup now checks `~/.config/benchbear/wiki.toml` and `./wiki.toml` before the legacy and Kodiak locations.
- `wiki.sh` and `wiki_server.py` start the Rust Inventory Hub alongside MkDocs and the Sync API, and build it if needed.
- `docs/inventory` and `docs/projects` are now real directories instead of absolute symlinks, so the folder syncs cleanly across machines.
- `mcp/server.py` and `app/wiki_app.py` hand off to the Rust binary.

### Removed
- The earlier Python inventory prototype (`app/wiki_app.py` HTTP server) and its placeholder barcode renderer, replaced by the Rust engine.

## [0.2.0] - 2026-11-27

- Pre-release snapshot published while the project was being separated from Kodiak.

[1.0.0]: https://github.com/morganlowe/BenchBear/releases/tag/v1.0.0
[0.2.0]: https://github.com/morganlowe/BenchBear/commit/96755f1
