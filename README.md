# BenchBear

**BenchBear** is a local-first hardware/software projects wiki paired with a Rust-powered parts inventory, storage bin/location tracker, supplier/cost rollup, project BOM manager, and 1D/2D thermal barcode label engine.

## Features

1. **MkDocs Material Explorer (`http://127.0.0.1:8000` / `http://wiki.local`)**: Interactive project catalog, generated Markdown inventory views, and embedded **Inventory & Barcodes** hub (`docs/inventory-hub.md`).
2. **Sync API (`http://127.0.0.1:8765`)**: Local catalog synchronization, AI doc tuning via Ollama, and project file serving (`sync_api.py`).
3. **Rust Inventory & Barcode Engine (`benchbear`, `http://127.0.0.1:8090`)**:
   - **Portable SQLite (`data/inventory.db`)**: Configured with `PRAGMA journal_mode = DELETE` and `PRAGMA synchronous = FULL` (no lingering `-wal`/`-shm` sidecars) so the whole `data/` folder can be synced cleanly across machines via cloud storage or Syncthing.
   - **Markdown & Snapshot Mirroring**: Atomic `data/snapshot.json` exports and Markdown tables (`inventory/` and `docs/inventory/`).
   - **Locations / Bins**: Structured `code`, `area`, `rack`, `drawer`, `BIN:<CODE>` barcodes, bin counts, and per-bin valuation.
   - **Suppliers & Multi-Supplier Quotes**: Vendor directory (DigiKey, Mouser, LCSC, Amazon, AliExpress, McMaster-Carr, Adafruit, SparkFun, or custom), MPNs, supplier SKUs, lead times, and a **Low-Stock Reorder Sheet** grouped by supplier.
   - **Costs & BOM Rollups**: Unit costs, extended stock values, valuation by category/location/supplier, BOM readiness/shortage costs, and atomic BOM stock deduction.
   - **1D/2D Barcodes & Thermal Labels**: Pure-Rust ISO/IEC 15417 Code 128 + QR Code SVG and vector PDF generation for `2x1`, `2.25x1.25`, `ql62x29`, and `ql62x42` thermal rolls, batch multi-page PDFs, plus image/camera decoding (`zbarimg` + pure-Rust `rqrr` QR fallback + DigiKey/Mouser/LCSC 2D bag parsing).
   - **Built-in MCP Server**: `benchbear mcp` (JSON-RPC 2.0 over stdio).

## Quick Start

```bash
# Copy example config (optional)
cp mkdocs.example.yml mkdocs.yml

# Build the Rust binary and launch MkDocs + Sync API + BenchBear Inventory Hub
./wiki.sh start
```

Or run the Rust Inventory & Barcode server standalone:

```bash
cargo build --release
./target/release/benchbear serve --port 8090
```

## Syncing Across Machines

All persistent inventory state lives inside `data/` (`data/inventory.db`, `data/snapshot.json`, `data/audit.jsonl`, `data/labels/`). Because SQLite uses `DELETE` journal mode (never `WAL`), syncing your BenchBear folder keeps parts, bins, suppliers, costs, and projects together cleanly. Close the server before switching machines, or restore/merge from `data/snapshot.json` anytime:

```bash
./target/release/benchbear import-snapshot data/snapshot.json
```

## Thermal Label CLI Examples

```bash
# Generate a 2x1 inch Combo (QR + Code 128) SVG label for part MCU-001
./target/release/benchbear label --kind part --id MCU-001 --barcode combo --preset 2x1 --format svg --out labels/MCU-001.svg

# Generate a Brother QL 62x42mm vector PDF bin label for BIN-A1
./target/release/benchbear label --kind bin --id BIN-A1 --barcode combo --preset ql62x42 --format pdf --out labels/BIN-A1.pdf

# Decode a barcode image and resolve the matching part or bin
./target/release/benchbear scan labels/MCU-001.png
```

## Integrating Back into Kodiak (`ProjectsWiki`)

BenchBear stays compatible with Kodiak's `~/.config/kodiak/wiki.toml` and includes a sync helper:

```bash
./scripts/sync_to_kodiak.sh --dry-run /path/to/Kodiak/ProjectsWiki
./scripts/sync_to_kodiak.sh /path/to/Kodiak/ProjectsWiki
```

## License

Licensed under the **GNU General Public License v3.0** (`GPL-3.0-only`). See [LICENSE](LICENSE).
