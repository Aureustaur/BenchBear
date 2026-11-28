# BenchBear

**A local-first workbench wiki: your hardware projects, parts inventory, storage bins, suppliers, costs, and scannable barcode labels in one folder.**

BenchBear pairs a [MkDocs Material](https://squidfunk.github.io/mkdocs-material/) project wiki with a single Rust binary that tracks every part on your bench: where it lives, who sells it, what it cost, which projects need it, and when to reorder. It prints real Code 128 and QR labels for parts and bins on thermal printers, and reads them back with a USB scanner, a webcam, or a photo.

Everything is stored in plain files inside the project folder (a SQLite database, a JSON snapshot, and Markdown tables), so you can sync the whole thing between machines with Nextcloud, Syncthing, or any cloud drive.

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
![Version](https://img.shields.io/badge/version-1.0.0-orange)
![Rust](https://img.shields.io/badge/Rust-2021-informational)

---

## Contents

- [Features](#features)
- [How it fits together](#how-it-fits-together)
- [Requirements](#requirements)
- [Installation](#installation)
- [Quick start](#quick-start)
- [Using the Inventory Hub](#using-the-inventory-hub)
- [Barcodes and labels](#barcodes-and-labels)
- [Scanning](#scanning)
- [Projects and BOMs](#projects-and-boms)
- [Data storage and syncing between machines](#data-storage-and-syncing-between-machines)
- [Configuration](#configuration)
- [Command reference](#command-reference)
- [REST API](#rest-api)
- [MCP server (AI assistants)](#mcp-server-ai-assistants)
- [Kodiak integration](#kodiak-integration)
- [Repository layout](#repository-layout)
- [Development](#development)
- [Troubleshooting](#troubleshooting)
- [Roadmap](#roadmap)
- [License](#license)

---

## Features

### Project wiki
- MkDocs Material site with a searchable, filterable **Project Explorer** (grid/list views, category pills, sort by name/created/modified, random "Surprise Me" preview).
- Auto-discovers project folders in your projects directory and generates a page for each one, optionally summarized by a local [Ollama](https://ollama.com) model. No cloud calls.
- Per-project overrides (title, category, overview) survive rebuilds.
- Navigation is regenerated automatically, including an **Inventory & Parts** tab.

### Inventory
- **Parts** with SKU, category, name, value/spec, scraped/searchable description, package, quantity, minimum stock, unit cost, currency, MPN, supplier SKU, product and datasheet URLs, local **Part Photo** & **Pinout / Wiring Diagram**, project tags, and notes.
- **URL Product Scraper**: Paste links from Amazon, Adafruit, SparkFun, LCSC, DigiKey, etc. to auto-extract title, specs, bullet descriptions, shortened canonical URLs, pack-divided pricing (with a **Packs / Final Qty / Final Cost** calculator), and product gallery candidates with **Possible Pinout** hints and full-size zoom.
- **Clickable Part Detail Modal**: Click any SKU or part name in the Inventory Hub or Wiki tables to inspect full descriptions, photos, zoomable pinout diagrams, specs, links, and stock history.
- **Locations / bins** with code, display name, area, rack, drawer, description, and a scannable `BIN:` barcode. Every bin shows its SKU count, unit count, and total value.
- **Suppliers** with website, order URL, currency, lead time, and shipping notes. Seeded with DigiKey, Mouser, LCSC, Amazon, AliExpress, McMaster-Carr, Adafruit, and SparkFun; add your own.
- **Multiple supplier quotes per part** (supplier SKU, MPN, unit cost, MOQ, URL, preferred flag).
- **Stock movement history** for every change: reason, note, old/new quantity, unit cost, supplier, and project. Also written to an append-only `audit.jsonl`.

### Costs
- Extended value per part, plus valuation rolled up by category, by location, and by supplier.
- **Low-stock reorder sheet** grouped by supplier, with suggested order quantities and estimated order totals.
- Restocking with a new unit cost updates the part's cost automatically.

### Project BOMs
- BOMs are read straight from project Markdown (`` `SKU` xN `` lines) or created in the UI.
- Each BOM shows need vs. have, bin location, supplier, line cost, shortage cost, and a READY / SHORTAGE badge.
- **Deduct a build** atomically: either every part is available and all quantities drop together, or nothing changes.

### Barcodes and labels
- Pure-Rust **Code 128** (ISO/IEC 15417) and **QR Code** generation. No external label software required.
- Output as **1:1-scale SVG**, **vector PDF**, **203-DPI PNG**, raw `.phomemo` ESC/POS payload, or a print-ready HTML page.
- Presets for 2"x1", 2.25"x1.25", Brother QL (62x29 mm, 62x42 mm), and **Phomemo M110 / M120 / M200 / M220** (40x30, 50x30, 40x20, 30x20, 50x80 mm) — plus arbitrary **Custom Sizes** in `mm` or `inches`.
- **Direct driverless Phomemo printing** over USB/Bluetooth (`GS v 0` ESC/POS rasterizer) on Linux (`/dev/usb/lp0`, `/dev/rfcomm0`), macOS (`/dev/cu.*`), and Windows (`COM*`).
- Part labels, bin labels (with a contents list), and **batch PDFs** (whole BOM or a selection of bins in one file).

### Scanning
- USB/Bluetooth barcode scanners work out of the box (keyboard-wedge input).
- **Camera scanning** in the browser, with automatic server-side decoding when the browser lacks `BarcodeDetector` (e.g. Firefox on Linux).
- **Decode from a photo** upload or from the command line.
- Understands BenchBear's own `SKU:` and `BIN:` codes, plain SKUs, MPNs, supplier SKUs, and the 2D barcodes printed on **DigiKey / Mouser** (ANSI MH10.8.2) and **LCSC** component bags.
- Scan modes: Lookup, Check-In (+1 or the bag quantity), Check-Out (-1), Move to Bin, Inspect Bin.

### Integration
- REST API for everything the UI does.
- Built-in **MCP server** with 18 tools so AI assistants can search, adjust, cost, and label your inventory.
- Drop-in compatible with **Kodiak's ProjectsWiki**, with a sync script.

---

## How it fits together

```mermaid
flowchart LR
    subgraph Browser
        W["Project Wiki<br/>:8000"]
        H["Inventory Hub<br/>:8090"]
    end
    W -- "embeds" --> H
    W --> M["MkDocs Material"]
    W --> S["Sync API (Python)<br/>:8765"]
    H --> B["benchbear (Rust)<br/>REST + UI + labels + decoder"]
    B --> DB[("data/inventory.db<br/>SQLite")]
    B --> SNAP["data/snapshot.json"]
    B --> MD["inventory/*.md<br/>docs/inventory/*.md"]
    MD --> M
    AI["AI assistant"] -- "MCP stdio" --> B
```

| Service | Default address | What it does |
|---|---|---|
| MkDocs Material | `http://benchbear.localhost:8000` (or `http://127.0.0.1:8000`) | The project wiki and generated inventory pages |
| Sync API | `http://benchbear.localhost:8765` | Catalog refresh, AI "Smart Tune" edits, project file serving |
| `benchbear` | `http://benchbear.localhost:8090` | Inventory Hub UI, REST API, labels, barcode decoding |

`./wiki.sh start` (or `benchbear.bat` on Windows) launches all three. Using `.localhost` works out of the box on Linux, macOS, and Windows with no `hosts` file edits and enables browser camera access (`getUserMedia`) over plain HTTP.

---

## Requirements

| Requirement | Needed for | Notes |
|---|---|---|
| Linux, macOS (Apple Silicon / Intel), or Windows 10/11 | Everything | Prebuilt release archives ship static binaries for all 4 targets |
| Rust 1.75+ and Cargo | Building `benchbear` from source | Not needed if you use a prebuilt release archive |
| Python 3.9+ | Wiki scripts (`wiki_server.py`, `mkdocs-material`) | Needed for the MkDocs project wiki; the Rust Inventory Hub runs standalone without Python |
| `mkdocs-material` | The wiki | `wiki.sh` (Linux/macOS) and `benchbear.bat` (Windows) create a local venv automatically if missing |
| `zbar` (`zbarimg`) | *Optional.* Decoding 1D barcodes from images | Without it, QR codes still decode via the built-in Rust decoder |
| Ollama | *Optional.* AI page generation and Smart Tune | Not required for standalone BenchBear or inventory management |

Install optional `zbar` on Linux: `sudo apt install zbar-tools` or `sudo pacman -S zbar`. On macOS: `brew install zbar`.

---

## Installation

### Prebuilt release packages & bundles (Windows x64, macOS Apple Silicon, Arch, Debian/Ubuntu & Fedora/RPM)

Download the matching installer or archive from the [Releases page](https://github.com/morganlowe/BenchBear/releases):
- **Windows (x64):** `benchbear-v1.0.0-windows-x86_64.zip` -> extract and double-click `benchbear.bat` (or run `.\benchbear.ps1 start`)
- **macOS (Apple Silicon arm64):** `benchbear-v1.0.0-macos-arm64.tar.gz` -> extract and run `./wiki.sh start`
- **Arch Linux:** `benchbear-1.0.0-1-x86_64.pkg.tar.zst` -> `sudo pacman -U benchbear-1.0.0-1-x86_64.pkg.tar.zst`, then run `benchbear-wiki start`
- **Debian / Ubuntu:** `benchbear_1.0.0_amd64.deb` -> `sudo apt install ./benchbear_1.0.0_amd64.deb`, then run `benchbear-wiki start`
- **Fedora / RHEL / openSUSE:** `benchbear-1.0.0-1.x86_64.rpm` -> `sudo dnf install ./benchbear-1.0.0-1.x86_64.rpm`, then run `benchbear-wiki start`
- **Portable Linux (x86_64):** `benchbear-v1.0.0-linux-x86_64.tar.gz` -> extract and run `./wiki.sh start`

> [!NOTE]
> On macOS, if Gatekeeper warns about an unsigned downloaded binary, run `xattr -d com.apple.quarantine ./benchbear` once inside the extracted folder.

### From source

```bash
git clone https://github.com/morganlowe/BenchBear.git
cd BenchBear
cargo build --release
cp mkdocs.example.yml mkdocs.yml
```

### Optional: point it at your projects

Create `~/.config/benchbear/wiki.toml` (see [Configuration](#configuration)) and set `projects_dir` to the folder that holds your project repos. If you skip this, BenchBear looks in `~/Projects`.

> [!NOTE]
> On first start the wiki scans `projects_dir` and creates a page for each project folder that does not have one yet. If Ollama is running, it writes a summary for code projects; otherwise it lists the folder's files.

---

## Quick start

```bash
cd BenchBear && ./wiki.sh start
# Or on Windows:
benchbear.bat
```

Then open:

- **Wiki:** http://benchbear.localhost:8000 (click **Parts & Barcodes** in the toolbar, or the **Inventory & Parts** tab)
- **Inventory Hub directly:** http://benchbear.localhost:8090

Stop everything with `./wiki.sh stop` (or `benchbear.bat stop` on Windows).

To run only the Inventory Hub in the foreground:

```bash
./target/release/benchbear serve --port 8090
```

On first launch BenchBear imports the sample parts from `inventory/*.md` and the BOMs from `projects/*.md` into `data/inventory.db`. Replace them with your own parts from the UI, or edit the Markdown tables before first launch.

---

## Using the Inventory Hub

The header shows live totals (SKUs, units, inventory value, low-stock count), a link back to the wiki, and a **Sync Markdown** button. Below it is the **scanner bar** (see [Scanning](#scanning)) and five tabs.

| Tab | What you can do |
|---|---|
| **Inventory** | Search and filter by category, location, supplier, or low stock. Adjust stock with -1/+1, edit any field, print a label, delete a part, or add a new one. Low-stock quantities are shown in red. |
| **Locations & Bins** | Add and edit bins, see SKU/unit/value per bin, jump to a bin's parts, print a bin label, or tick several bins and print them all as one PDF. |
| **Suppliers & Costs** | Valuation cards, value by category and by location, the supplier list, and the reorder sheet grouped by supplier. |
| **Project BOMs** | Every BOM with readiness, costs, and shortages. Print labels for every part in a BOM, deduct one build, or create/update a BOM by pasting `SKU xQTY` lines. |
| **Label Studio** | Choose a part or bin, barcode style, and label size; see a live 1:1 preview; print, or download PDF/SVG. |

Typing a location or supplier name that doesn't exist yet (when adding or editing a part) creates it automatically.

---

## Barcodes and labels

### What gets encoded

| Item | QR code contains | Code 128 contains |
|---|---|---|
| Part | `SKU:<SKU>` (e.g. `SKU:MCU-001`) | `<SKU>` (e.g. `MCU-001`) |
| Bin / location | `BIN:<CODE>` (e.g. `BIN:BIN-A1`) | `<CODE>` (e.g. `BIN-A1`) |

Code 128 uses the short form so bars stay wide enough to scan on a 2"-wide label. You can set a custom barcode value for any part or bin; the scanner resolves both.

### Label presets

| Preset ID | Size | Typical use |
|---|---|---|
| `2x1` | 2" × 1" (50.8 × 25.4 mm) | Standard thermal part/drawer label (default) |
| `2.25x1.25` | 2.25" × 1.25" (57.15 × 31.75 mm) | Part label with room for specs and supplier |
| `ql62x29` | 62 × 29 mm | Brother QL DK-1209 |
| `ql62x42` | 62 × 42 mm | Bin labels with a contents list (default for bins) |

### Barcode styles

| Style | Description |
|---|---|
| `combo` | QR code plus a Code 128 bar along the bottom (default) |
| `code128` | 1D barcode only, works with every scanner |
| `qr` | 2D only, largest QR for phone cameras |

### Printing tips

- **PDF is the most reliable format.** Page size is set exactly to the label size, so print at 100% / "Actual size" with no scaling.
- In the browser **Print** dialog, set margins to *None* and scaling to *100%*. The print page already sets `@page` to the label size.
- On Brother QL printers, pick the matching media (e.g. 62 mm × 29 mm) in the driver.
- 203 dpi thermal printers handle the `2x1` Code 128 at typical SKU lengths. Keep SKUs short (8–10 characters) for the best margin.

### From the command line

```bash
# Part label, combo barcode, 2x1, SVG
./target/release/benchbear label --kind part --id MCU-001 --barcode combo --preset 2x1 --format svg --out labels/MCU-001.svg

# Bin label, Brother QL 62x42, PDF
./target/release/benchbear label --kind bin --id BIN-A1 --barcode combo --preset ql62x42 --format pdf --out labels/BIN-A1.pdf

# Same thing through the wrapper script
./wiki.sh labels --kind bin --id BIN-A1 --preset ql62x42 --format pdf --out labels/BIN-A1.pdf
```

---

## Scanning

The scanner bar is always at the top of the Inventory Hub.

1. **USB/Bluetooth scanner:** click the input (it's focused on load), scan, and the action runs on Enter. Any scanner that acts as a keyboard works.
2. **Camera:** click **Camera Scan**. Chrome/Edge decode in the browser; other browsers send frames to the server, which decodes with `zbarimg` or the built-in QR decoder.
3. **Image:** click **Scan Image** and pick a photo or screenshot.

| Mode | On a part scan | On a bin scan |
|---|---|---|
| Lookup / Jump | Filters the inventory to that part | Shows the bin's parts |
| Check-In (+1) | Adds 1, or the quantity encoded on a DigiKey/Mouser/LCSC bag | Shows the bin's parts |
| Check-Out (-1) | Removes 1 | Shows the bin's parts |
| Move to Bin | Moves the part to the bin chosen in the dropdown | Shows the bin's parts |
| Inspect Bin | Filters to the part | Shows the bin's parts and value |

**What a scan matches, in order:** `BIN:` codes → part barcode values, SKUs, MPNs, supplier SKUs (including alternate supplier quotes) → the MPN/supplier SKU/quantity inside a supplier bag barcode → bin codes without a prefix.

From the command line:

```bash
./target/release/benchbear scan photo-of-label.png
```

---

## Projects and BOMs

Any Markdown file in `projects/` can carry a BOM. BenchBear picks up every line containing a backticked SKU followed by `x` and a quantity:

```markdown
---
project: rover
status: active
---
# Autonomous Ground Rover
## BOM
- `MCU-001` x1
- `SEN-002` x2
- `CON-002` x2
- `HDW-001` x8
```

The project's `# Heading` becomes the BOM title and the file name becomes its slug. Repeated SKUs are summed. BOMs are imported once; after that, edit them in the **Project BOMs** tab (or with the API/MCP) so your changes are kept. Markdown files are also copied into `docs/projects/` so they appear in the wiki.

---

## Data storage and syncing between machines

All inventory state lives in `data/`:

| File | Contents |
|---|---|
| `data/inventory.db` | The SQLite database (source of truth) |
| `data/snapshot.json` | Full JSON export, rewritten atomically after every change |
| `data/audit.jsonl` | Append-only log of every change |
| `data/labels/` | Labels generated through the MCP server |

After every change BenchBear also regenerates readable Markdown tables in `inventory/` and `docs/inventory/`: one page per category plus `locations.md`, `suppliers.md`, and `valuation.md`.

**Syncing.** SQLite runs in `DELETE` journal mode with full synchronous writes, so there are no `-wal`/`-shm` side files and the database is always a single, complete file between writes. That makes the BenchBear folder safe to sync with Nextcloud, Syncthing, or a cloud drive, with one rule: **run the server on one machine at a time** and let the sync finish before starting it on another.

**Backup and restore.**

```bash
# Write snapshot.json and the Markdown tables now
./target/release/benchbear export

# Merge a snapshot into the current database (upserts; nothing is deleted)
./target/release/benchbear import-snapshot data/snapshot.json
```

If a sync conflict ever damages the database, move `inventory.db` aside, start BenchBear (it creates a fresh one), and import `snapshot.json`.

> [!IMPORTANT]
> `data/`, `mkdocs.yml`, and your personal `docs/*.md` and `projects/*.md` pages are in `.gitignore`. Your inventory and private project notes never get pushed to Git by accident.

---

## Configuration

BenchBear reads the first config file it finds:

1. The path in `WIKI_CONFIG`
2. `~/.config/benchbear/wiki.toml`
3. `./wiki.toml` (in the BenchBear folder)
4. `~/.config/projects-parts-wiki/wiki.toml`
5. `~/.config/kodiak/wiki.toml` (so it works unchanged inside Kodiak)

Copy [`config.example.toml`](config.example.toml) to get started:

```toml
site_name = "BenchBear"
projects_dir = "~/Projects"
data_dir = "./data"
site_domain = "bench.bear"

ollama_url = "http://127.0.0.1:11434"
ollama_model = "qwen2.5-coder:7b"

port_web = 8000
port_api = 8765
port_inventory = 8090

default_currency = "USD"
default_label_preset = "2x1"   # 2x1 | 2.25x1.25 | ql62x29 | ql62x42
overrides_file = "~/.config/benchbear/project_overrides.json"

[categories]
"Hardware & Electronics" = ["hardware", "pcb", "kicad", "sensor", "display"]
"Embedded & Firmware" = ["esp32", "rp2040", "arduino", "firmware"]
"General & Prototypes" = []
```

`[categories]` maps wiki categories to keywords; a project goes in the first category whose keyword matches its folder name or text. A category with an empty list catches everything else.

### Environment variables

Environment variables override the config file; command-line flags override both.

| Variable | Overrides |
|---|---|
| `WIKI_CONFIG` | Config file path |
| `WIKI_ROOT` | BenchBear folder (for the Rust binary) |
| `WIKI_DATA_DIR` | `data_dir` |
| `PROJECTS_DIR` | `projects_dir` |
| `WIKI_SITE_NAME` | `site_name` |
| `WIKI_DOMAIN` | `site_domain` |
| `WIKI_PORT_WEB` / `WIKI_PORT_API` / `WIKI_PORT_INVENTORY` | Ports |
| `WIKI_CURRENCY` | `default_currency` |
| `WIKI_LABEL_PRESET` | `default_label_preset` |
| `OLLAMA_URL` / `OLLAMA_MODEL` | Ollama settings |

### `benchbear.localhost` & Custom Domains

By default BenchBear uses `http://benchbear.localhost:8000`, which works automatically across Linux, macOS, and Windows with no `hosts` file changes. If you want a custom hostname on port 80 (such as `http://bench.bear`), run `./wiki.sh setup` with `site_domain` configured in `~/.config/benchbear/wiki.toml`.

---

## Command reference

### `wiki.sh`

| Command | Description |
|---|---|
| `./wiki.sh start` | Build if needed, sync, and start all three services in the background |
| `./wiki.sh stop` | Stop all services |
| `./wiki.sh restart` | Restart (uses the systemd user service if it's active) |
| `./wiki.sh status` | Report whether it's running |
| `./wiki.sh logs` | Follow the log (`/tmp/projects-wiki.log`) |
| `./wiki.sh daemon` | Run everything in the foreground |
| `./wiki.sh setup` | Install dependencies, optional hosts/port-80 setup, and the `wiki` shell shortcut, then start |
| `./wiki.sh sync` | Export inventory Markdown and regenerate the project catalog and navigation |
| `./wiki.sh build [--project NAME \| --all]` | Generate project pages with Ollama |
| `./wiki.sh build-rust` | `cargo build --release` |
| `./wiki.sh labels <label options>` | Run `benchbear label` |
| `./wiki.sh check-update` | Check GitHub Releases for a newer version of BenchBear |
| `./wiki.sh update` | Pull updates from GitHub (clean tree), rebuild, and restart |

`wiki.sh start` also links `~/.local/bin/wiki` to the script, so afterwards you can just type `wiki start`.

### `benchbear`

Global options: `--wiki-root <PATH>` and `--data-dir <PATH>`.

| Command | Description |
|---|---|
| `benchbear serve [--host 127.0.0.1] [--port 8090]` | Start the Inventory Hub and REST API |
| `benchbear mcp` | Run the MCP server on stdin/stdout |
| `benchbear export [--format all\|snapshot\|markdown]` | Write the snapshot and/or Markdown tables |
| `benchbear import-snapshot <FILE>` | Merge a snapshot into the database |
| `benchbear migrate-md` | Import parts and BOMs from Markdown (existing SKUs and BOMs are left alone) |
| `benchbear label --kind part\|bin --id <ID> [--barcode combo\|code128\|qr] [--preset <ID>] [--format svg\|pdf] --out <FILE>` | Generate a label |
| `benchbear scan <IMAGE>` | Decode barcodes in an image and show what they match |
| `benchbear --version` | Print the version |

---

## REST API

Base URL: `http://127.0.0.1:8090`. All endpoints return JSON unless noted. CORS is open so the wiki and other local tools can call it.

| Method | Path | Description |
|---|---|---|
| GET | `/api/health` | Status, database path, record counts, whether `zbarimg` is available |
| GET | `/api/parts?q=&category=&location=&supplier=&low_stock=1` | List/search parts |
| POST | `/api/parts` | Create or update a part |
| GET | `/api/parts/{sku}` | Part with supplier quotes and the last 50 movements |
| PUT | `/api/parts/{sku}` | Update a part |
| DELETE | `/api/parts/{sku}` | Delete a part |
| POST | `/api/parts/{sku}/adjust` | `{"delta": -2, "reason": "build", "note": "", "unit_cost": 1.25, "supplier_id": 1, "project_slug": "rover"}` |
| POST | `/api/parts/{sku}/move` | `{"location_code": "BIN-B2", "note": ""}` |
| POST | `/api/parts/{sku}/suppliers` | Add/update a supplier quote |
| DELETE | `/api/parts/{sku}/suppliers/{id}` | Remove a supplier quote |
| GET / POST | `/api/locations` | List / create or update bins |
| PUT / DELETE | `/api/locations/{code}` | Update / delete a bin |
| GET | `/api/locations/{code}/parts` | Parts in a bin |
| GET / POST | `/api/suppliers` | List / create or update suppliers |
| PUT / DELETE | `/api/suppliers/{id}` | Update / delete a supplier |
| GET / POST | `/api/boms` | List BOM reports / create or replace a BOM |
| POST | `/api/boms/{slug}/deduct` | `{"multiplier": 1, "note": ""}`, all-or-nothing |
| GET | `/api/valuation` | Totals and breakdowns by category, location, and supplier |
| GET | `/api/reorder` | Low-stock parts grouped by supplier |
| GET | `/api/movements?limit=100` | Recent stock movements |
| GET | `/api/labels/presets` | Label sizes |
| GET | `/api/labels/part/{sku}.{svg\|pdf\|html}?barcode=&preset=` | Part label (`image/svg+xml`, `application/pdf`, or print page) |
| GET | `/api/labels/bin/{code}.{svg\|pdf\|html}?barcode=&preset=` | Bin label |
| POST | `/api/labels/batch.pdf` | `{"preset": "2x1", "barcode": "combo", "items": [{"kind": "part", "id": "MCU-001", "copies": 2}]}` returns a multi-page PDF |
| POST | `/api/barcodes/decode` | Multipart image upload or `{"image_base64": "..."}` |
| GET | `/api/barcodes/resolve?code=...` | Resolve a scanned string to a part or bin |
| POST | `/api/export` | Rewrite the snapshot and Markdown now |

Example:

```bash
curl -s -X POST http://127.0.0.1:8090/api/parts/MCU-001/adjust \
  -H 'Content-Type: application/json' \
  -d '{"delta": 10, "reason": "restock", "unit_cost": 3.95, "note": "DigiKey order"}'
```

---

## MCP server (AI assistants)

`benchbear mcp` speaks the Model Context Protocol over stdio, so assistants like Claude Desktop, Antigravity, or Kodiak can work with your inventory directly. Add it to your client's MCP config (template in [`configs/mcp_config.json`](configs/mcp_config.json)):

```json
{
  "mcpServers": {
    "benchbear": {
      "command": "/path/to/BenchBear/target/release/benchbear",
      "args": ["--wiki-root", "/path/to/BenchBear", "mcp"]
    }
  }
}
```

| Tool | Purpose |
|---|---|
| `search_parts` | Search by text, category, location, supplier, or low stock |
| `get_part` | Full part detail, supplier quotes, movement history |
| `add_part` / `update_part` | Create or update a part |
| `adjust_stock` | Change quantity, with optional restock cost and note |
| `move_part` | Move a part to another bin |
| `list_locations` / `upsert_location` | Read and manage bins |
| `list_suppliers` / `upsert_supplier` / `add_part_supplier` | Read and manage suppliers and quotes |
| `get_valuation` | Inventory value and breakdowns |
| `get_reorder_list` | What to buy, grouped by supplier |
| `read_project` / `check_bom` / `deduct_bom` | Read a project, check its BOM, deduct a build |
| `generate_label` | Write a label SVG/PDF to `data/labels/` |
| `decode_barcode` | Decode an image file and resolve it |

`mcp/server.py` is a wrapper that hands off to the Rust binary when it's built (and falls back to a basic Markdown-only mode when it isn't).

---

## Kodiak integration

BenchBear began as Kodiak's ProjectsWiki and stays compatible with it: it reads `~/.config/kodiak/wiki.toml`, uses the same ports and layout, and finds Kodiak's mkdocs virtualenv.

To bring the inventory features back into a Kodiak checkout:

```bash
./scripts/sync_to_kodiak.sh --dry-run /path/to/Kodiak/ProjectsWiki   # preview
./scripts/sync_to_kodiak.sh /path/to/Kodiak/ProjectsWiki
cd /path/to/Kodiak/ProjectsWiki && cargo build --release && ./wiki.sh sync
```

The script copies the Rust crate, the wiki scripts, the MCP wrapper, and `docs/inventory-hub.md`, and adds the **Parts & Barcodes** button to Kodiak's `docs/index.md`. Kodiak's own project pages, `projects_inventory.json`, and config are left untouched. See [MIGRATION.md](MIGRATION.md).

---

## Repository layout

```text
BenchBear/
├── Cargo.toml / Cargo.lock      Rust crate (binary: benchbear)
├── src/
│   ├── main.rs                  CLI
│   ├── config.rs                Config file / env / flag resolution
│   ├── db.rs                    SQLite schema, queries, costing, barcode resolution, Markdown import
│   ├── models.rs                Data types
│   ├── export.rs                snapshot.json and Markdown table export
│   ├── web.rs                   REST API (Axum)
│   ├── ui.rs, ui_page.html      Inventory Hub web app (no external dependencies)
│   ├── mcp.rs                   MCP server
│   └── barcodes/
│       ├── code128.rs           Code 128 encoder
│       ├── qr.rs                QR encoder
│       ├── labels.rs            Label layouts, SVG and print HTML
│       ├── pdf.rs               Vector PDF writer
│       └── decode.rs            zbarimg + Rust QR decoding
├── wiki.sh                      Launcher and service controller
├── wiki_server.py               Cross-platform runner
├── wiki_config.py               Shared Python config loader
├── make_wiki.py                 Builds the project catalog and mkdocs.yml navigation
├── build_wiki.py                Ollama page generator
├── sync_api.py                  Sync API service
├── inspect_projects.py          Indexes project folder contents
├── rebuild_accurate_docs.py     Rebuilds pages with file/media listings
├── docs/                        Wiki source (index.md, inventory-hub.md, theme assets)
├── inventory/                   Sample part tables (imported on first run, then regenerated)
├── projects/                    Project pages with BOMs
├── mcp/                         MCP wrapper and docs
├── configs/                     MCP, Kodiak, and shell helper examples
├── scripts/sync_to_kodiak.sh    Kodiak backport script
├── config.example.toml          Config template
└── mkdocs.example.yml           Starter mkdocs.yml
```

---

## Development

```bash
cargo test                 # unit and integration tests
cargo build --release
./target/release/benchbear --wiki-root . serve --port 18090
```

The test suite covers the Code 128 tables and encoder, QR encoding, PDF structure, and an end-to-end database run: bins, suppliers, costed parts, stock adjustments, low-stock detection, valuation, reorder grouping, barcode resolution (including a DigiKey bag payload), BOM deduction, and a snapshot round-trip.

To check that labels really scan, render one and read it back:

```bash
./target/release/benchbear label --kind part --id MCU-001 --barcode combo --format pdf --out /tmp/l.pdf
gs -q -dNOPAUSE -dBATCH -sDEVICE=png16m -r300 -sOutputFile=/tmp/l.png /tmp/l.pdf
zbarimg /tmp/l.png
```

Contributions are welcome. Please keep emojis out of code and scripts (Kodiak compatibility) and run `cargo test` before opening a pull request.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `Address already in use` | Something else is on 8000/8765/8090. Run `./wiki.sh stop`, or change ports in `wiki.toml`. |
| Inventory tab in the wiki is blank | The Hub isn't running or is on another port. Check `./wiki.sh status` and http://127.0.0.1:8090. |
| `MkDocs was not found` | Run `./wiki.sh setup`, or `pip install mkdocs-material pyyaml`. |
| Images decode QR but not Code 128 | Install `zbar` (`zbarimg`). `/api/health` shows `"zbar_available"`. |
| Camera button does nothing | Browsers only allow cameras on `localhost`/`127.0.0.1` or HTTPS. Use `http://127.0.0.1:8090`, not a LAN IP. |
| `curl` to localhost returns 400 | An `http_proxy` variable is intercepting it. Use `curl --noproxy '*' ...`. |
| Labels print too small or shifted | Print the PDF at 100% / Actual size with margins set to None, and select the matching media size in the printer driver. |
| `error while loading shared libraries: libsqlite3.so.0` | Install SQLite (`sqlite` on Arch, `libsqlite3-0` on Debian/Ubuntu). |
| My edits to `inventory/*.md` don't show up | After first import, the database is the source of truth and the Markdown is regenerated from it. Edit in the UI, or use `migrate-md` for *new* SKUs. |

---

## Roadmap

Ideas for future releases:

- Direct printing to Brother QL / Zebra printers over CUPS
- Avery-style label sheets (Letter/A4)
- Supplier price and stock lookups (DigiKey, Mouser, LCSC APIs)
- Multi-location stock per part (split quantities across bins)
- Prebuilt binaries for macOS and Windows

---

## License

BenchBear is free software, released under the **GNU General Public License v3.0** (`GPL-3.0-only`). You may use, study, share, and modify it; if you distribute it or a modified version, you must do so under the same license with source available. See [LICENSE](LICENSE).

Copyright © 2026 Aureus K'Tharr.
