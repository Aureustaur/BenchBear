<div align="center">
  <a id="readme-top"></a>
  <h1>
    <img src="assets/benchbear-logo.svg" alt="BenchBear" width="440" />
  </h1>

  **Local-first hardware projects wiki, parts inventory, BOMs, and thermal barcode labels in Rust. No account, no cloud lock-in, no nonsense.**

  [![Version: v1.9.0](https://img.shields.io/badge/Version-v1.9.0-success.svg)](https://github.com/Aureustaur/BenchBear/releases)
  [![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-blue.svg)](LICENSE)
  [![Platform: Linux | Windows | macOS](https://img.shields.io/badge/Platform-Linux_%7C_Windows_%7C_macOS-orange.svg)](#install)
  [![Stack: Rust | SQLite | MkDocs](https://img.shields.io/badge/Stack-Rust_%7C_SQLite_%7C_MkDocs-red.svg)](#architecture)
  [![Local-First: No Account | No Telemetry](https://img.shields.io/badge/Local--First-No_Account_%7C_No_Telemetry-success.svg)](#why-benchbear)

  [**Releases**](https://github.com/Aureustaur/BenchBear/releases) · [**Report Bug**](https://github.com/Aureustaur/BenchBear/issues) · [**Request Feature**](https://github.com/Aureustaur/BenchBear/issues) · [**Security**](SECURITY.md)

  ---

  [Why BenchBear](#why-benchbear) · [Bear Built Ecosystem](#bear-built-ecosystem) · [Architecture](#architecture) · [Features](#features) · [Install](#install) · [Build](#build-from-source) · [Workflows](#how-to-use-benchbear) · [CLI & API](#command-reference) · [MCP & Kodiak](#mcp-server--kodiak-integration) · [FAQ](#faq) · [Security](#security-and-privacy) · [License](#license--acknowledgements)
</div>

---

![BenchBear Project Explorer](docs/screenshots/project-explorer.png)

---

BenchBear pairs a [MkDocs Material](https://squidfunk.github.io/mkdocs-material/) hardware project wiki with a single static Rust binary (`benchbear`, with bundled SQLite) that tracks every component on your bench: where it lives, who sells it, what it actually cost after pack splits and tax, which project BOMs need it, and when to reorder. It generates crisp ISO/IEC 15417 Code 128 and QR labels, prints directly to **Phomemo M110 / M120 / M200 / M220** thermal printers without vendor cloud apps, and reads labels or distributor bags back via USB scanner, webcam, or photo.

Everything stays in plain files inside one portable folder (`data/` SQLite DB, JSON snapshot, append-only audit log, local part photos/pinouts, and generated Markdown tables), so you can sync your workshop across computers with Nextcloud, Syncthing, or any drive. Local Ollama project summaries and the 18-tool stdio MCP server are completely optional and never required.

## Bear Built Ecosystem

BenchBear originated as [Kodiak](https://github.com/Aureustaur/BenchBear#mcp-server--kodiak-integration)'s local `ProjectsWiki` and sits alongside the Bear Built desktop creative tools — each maintained as an independent local-first repository with its own releases:

| Application | Focus | Repository |
| :--- | :--- | :--- |
| **BenchBear** | Hardware project wiki, parts inventory, BOMs, and driverless thermal barcode labels | **This repository** |
| **[ImageBear](https://github.com/Aureustaur/ImageBear)** | Raster and vector image editing, text, layer styles, and animation (`editor-core`) | `Aureustaur/ImageBear` |
| **[InkBear](https://github.com/Aureustaur/InkBear)** | Layer-based painting and illustration studio built on `editor-core` | `Aureustaur/InkBear` |
| **[CutBear](https://github.com/Aureustaur/CutBear)** | Sign-vinyl cutting, nesting, preflight, and HP-GL / GP-GL / DMPL plotter output | `Aureustaur/CutBear` |
| **[SliceBear](https://github.com/Aureustaur/SliceBear)** | Deterministic Rust 3D slicer with TOML profiles and two-way BenchBear filament spool sync | `Aureustaur/SliceBear` |

---

## Why BenchBear?

Every hardware builder eventually runs into scattered drawers, buried distributor receipts, missing GPIO pinouts, and thermal label apps that demand an account or refuse to run on Linux. BenchBear replaces cloud SaaS lock-in with one self-hosted workbench:

> **Core Philosophy:** Local-first SQLite + plain-file portability + driverless thermal labels + optional (never mandatory) local AI.

* **Portable and offline by default:** Zero accounts, zero telemetry, and no external database server. SQLite runs in `DELETE` journal mode so `data/inventory.db`, `data/snapshot.json`, `data/images/`, and `inventory/*.md` sync cleanly in one folder.
* **Real parts, real prices, real pinouts:** Paste a store URL (or paste browser page source when a store presents a bot check) to extract specs, photos, candidate wiring/pinout diagrams, and split pack/tax totals into exact per-unit costs.
* **Accurate catalog hygiene:** Category, bin, and supplier dropdowns with inline creation, automatic sequential SKU sync, live multi-signal duplicate detection with one-click stock merging, and a bulk **Audit Categories** classifier keep large inventories clean.
* **Driverless thermal printing and bag scanning:** Render exact-mm/inch Code 128 and QR labels, stream 203-DPI ESC/POS payloads straight to Phomemo M110/M120/M200/M220 printers over USB or Bluetooth serial, and decode DigiKey/Mouser (ANSI MH10.8.2) or LCSC 2D bag codes.

---

## Architecture

BenchBear runs as either the full three-service Workbench (MkDocs Explorer + Python Sync API + Rust Inventory Hub) or the standalone single-binary Rust Inventory Hub (`benchbear serve`):

```mermaid
flowchart TD
    subgraph Browser["Browser (http://benchbear.localhost)"]
        W["Project Wiki &amp; Explorer (:8000)"]
        H["Inventory Hub &amp; Label Studio (:8090)"]
    end

    W -- "embeds" --> H
    W --> M["MkDocs Material"]
    W --> S["Sync API (Python, :8765)"]
    S -. "optional local AI" .-> OL["Ollama (127.0.0.1:11434)"]

    H --> B["benchbear (Rust Binary)<br/>Axum REST + UI + Scraper + Labels + Decoder + Phomemo"]
    B --> DB[("data/inventory.db<br/>Bundled SQLite")]
    B --> IMG["data/images/<br/>Local Photos &amp; Pinouts"]
    B --> SNAP["data/snapshot.json &amp; audit.jsonl"]
    B --> MD["inventory/*.md &amp; docs/inventory/*.md"]
    MD --> M
    AI["MCP Client (Optional)"] -- "stdio JSON-RPC 2.0" --> B
```

### Default Services

| Service | Default address | What it does |
| :--- | :--- | :--- |
| **MkDocs Material** | `http://benchbear.localhost:8000` (or `http://127.0.0.1:8000`) | Project wiki, Explorer UI, and generated inventory pages |
| **Sync API** | `http://benchbear.localhost:8765` | Catalog refresh, optional Ollama Smart Tune edits, project asset serving |
| **`benchbear`** | `http://benchbear.localhost:8090` | Inventory Hub UI, REST API, Label Studio, Phomemo print, barcode decoder |

Using **`benchbear.localhost`** works automatically under RFC 6761 on Windows, macOS, and Linux with zero `hosts` file edits, and modern browsers treat `.localhost` as a secure context so camera barcode scanning (`getUserMedia`) works over plain HTTP.

<details>
<summary><strong>Repository Layout (Click to expand)</strong></summary>
<br />

```text
BenchBear/
├── Cargo.toml / Cargo.lock        Rust crate (binary: benchbear, bundled SQLite)
├── src/
│   ├── main.rs                    CLI entrypoint
│   ├── config.rs                  Config file / env / CLI resolution
│   ├── db.rs                      SQLite schema, costing, search, BOMs, 41-category taxonomy & audit
│   ├── models.rs                  Shared data structures & API payloads
│   ├── printing.rs                3D Printing Bench & SliceBear filament.toml sync
│   ├── scrape.rs                  URL/HTML scraper, pinout detector, image cache, pack parser
│   ├── update.rs                  On-demand GitHub Releases update checker
│   ├── export.rs                  snapshot.json, Markdown tables, combined MD & RFC 4180 CSV
│   ├── web.rs                     Axum REST API & static UI server
│   ├── ui.rs, ui_page.html        Self-contained Inventory Hub & Label Studio web app
│   ├── mcp.rs                     18-tool stdio MCP server
│   └── barcodes/
│       ├── code128.rs             ISO/IEC 15417 Code 128 encoder
│       ├── qr.rs                  QR encoder
│       ├── labels.rs              Presets, custom mm/in dimensions, SVG & HTML layouts
│       ├── pdf.rs                 Vector PDF writer
│       ├── phomemo.rs             203-DPI PNG & ESC/POS Phomemo M110-M220 direct driver
│       └── decode.rs              zbarimg + native Rust QR decoding + DigiKey/Mouser/LCSC parser
├── assets/                        benchbear-logo.svg, benchbear-icon.svg/.png & Bear Built footer logos
├── packaging/                     Arch PKGBUILD, .deb/.rpm builder, desktop entry, wrapper
├── .github/
│   ├── scripts/release-notes.sh   Automated structured GitHub release notes generator
│   └── workflows/release.yml      Cross-platform CI build (Windows, macOS, Arch, Deb, RPM)
├── release-notes/                 Per-release highlight notes (v1.0.0 - v1.9.0)
├── 3d_printing.md                 3D Printing Bench & SliceBear integration spec
├── wiki.sh                        Linux/macOS service manager
├── benchbear.bat / benchbear.ps1  Windows launchers
├── wiki_server.py / wiki_config.py Cross-platform service runner & workspace config
├── make_wiki.py / build_wiki.py   Project catalog & optional Ollama page builder
├── sync_api.py                    Sync, Smart Tune, project folder & PDF export local API
├── wiki_pdf.py                    Zero-dependency Markdown-to-PDF renderer for project articles
├── docs/                          Wiki source, Explorer JS/CSS, settings.md, benchbear-icon.png, screenshots
├── inventory/                     Generated Markdown part & valuation tables
├── projects/                      Project pages & BOM examples
├── mcp/                           Python MCP shim & tool reference
├── scripts/sync_to_kodiak.sh      Kodiak backport helper
├── scripts/dev_sync.sh            Local dev UI live-reload & Kodiak sync helper
├── SECURITY.md                    Supported versions, security scope & reporting policy
└── MIGRATION.md                   Kodiak ProjectsWiki compatibility notes
```

</details>

<div align="right"><a href="#readme-top">↑ Back to top</a></div>

---

## Features

| Area | What is included |
| :--- | :--- |
| **Project Wiki & Explorer** | MkDocs Material site with auto-indexed workspaces from **multiple project folders**, category filtering, Grid/List views, `Quick Peek`, random discovery, `project_overrides.json` preservation, and optional Ollama summaries / Smart Tune editing. |
| **Project PDF Export & Print** | **Export PDF** and **Print** buttons on every project summary page and in Quick Peek, rendered locally by the zero-dependency `wiki_pdf.py` (no browser plugins, no network). |
| **Settings & Dark/Light Theme** | Dedicated **Settings** page (`docs/settings.md`) with live workbench stats, database and media storage sizes, service health, boot toggle, **Wiki Project Folders** manager (in-browser **Browse...** picker and **Remove**), directory re-scans, category audit, export links, and **Dark (default) / Light** palette switching synced across Wiki and Inventory Hub. |
| **Inventory Hub & Compact UI** | Embedded or standalone UI with a `44px` sticky `.topbar`, clickable **Low** stock pill, unified navigation + scanner bar, single-row filter toolbar (`/` shortcut), 7-column overflow-free table, inline `−` / `+` steppers, and clickable valuation drill-downs. |
| **Dropdowns, Auto-SKU & Duplicate Guards** | `<select>` dropdowns for Category, Location/Bin, and Primary Supplier with inline `+ Add new ...` creation, automatic category-synced sequential SKUs (`GET /api/parts/next-sku`), and live multi-signal duplicate detection (`#pfDupBanner`) with one-click stock merging. |
| **41-Category Taxonomy & Classifier** | 41 built-in categories (MCU, Sensors, Displays, BMS, Motor Drivers, 3D Printer Parts, and more) with unique 3-letter SKU prefixes and readable labels, a one-time automatic rescan of legacy parts on upgrade, and an **Audit Categories** modal (`#catAuditDialog`) to review and reclassify parts atomically. |
| **URL Scraper & Pack/Tax Costing** | Extracts titles, canonical URLs, supplier SKUs, specs, bullets, and pinout-flagged gallery images from Amazon, Adafruit, SparkFun, LCSC, DigiKey, and general stores; automatically opens **Paste HTML** when a store blocks scraping; splits pack counts and tax-included totals into exact unit costs. |
| **Locations, Suppliers & Valuation** | Bins with Area/Rack/Drawer and `BIN:` barcodes, alternate supplier quotes, lead times, valuation rollups by category/bin/supplier, and supplier-grouped **Low-Stock Reorder** lists. |
| **Project BOMs & Atomic Deduction** | Reads `` `SKU` xN `` from project Markdown or edits BOMs in the UI, computes `READY` / `SHORTAGE` status, prints BOM label batches, and deducts full builds in an all-or-nothing transaction logged to `data/audit.jsonl`. |
| **3D Printing Bench & SliceBear Sync** | Tracks filament spools (live remaining-gram bars, use/refill logging, low-stock count), printer profiles, and print jobs linked to BOM part SKUs with automatic one-time deduction; stores spool defaults and per-printer calibration (`[spools.machines.<machine_id>]` via `calibration_json`) with table badges and a collapsible tuning editor; and runs manual two-way SliceBear sync with conflict resolution and kept-delete tombstones (see [`3d_printing.md`](3d_printing.md)). |
| **Label Studio & Phomemo Printing** | One-click **Print Label** / **Print Barcode** quick-print dialog with live preview and Phomemo roll presets, plus a pure-Rust Code 128 + QR generator exporting 1:1 SVG, vector PDF, 203-DPI PNG, print HTML, and raw `.phomemo` ESC/POS (`GS v 0`) payloads; presets for 2"x1", 2.25"x1.25", Brother QL, Phomemo M110–M220, and custom `mm` / `in` sizes; direct USB and Bluetooth serial printing. |
| **Barcode & Bag Scanning** | USB/Bluetooth keyboard-wedge scanners, browser webcam scanning (with server fallback for Firefox/Linux), photo upload, `benchbear scan`, and automatic quantity/MPN parsing for DigiKey/Mouser (ANSI MH10.8.2) and LCSC 2D bag codes. |
| **Browser Inventory Exports** | Export full or filtered inventory straight from the browser (`#exportDialog`) as a single combined Markdown sheet, RFC 4180 CSV, JSON snapshot, or one-click **Copy Markdown** to clipboard. |
| **REST API & 18-Tool MCP Server** | Full Axum HTTP JSON API (`:8090`) and built-in stdio JSON-RPC 2.0 MCP server (`benchbear mcp`) for local tools and AI assistants. |

<details>
<summary><strong>Visual Tour (6 Screenshots — Click to expand)</strong></summary>
<br />

* **Project Explorer & Search** — Auto-indexed project cards, category pills, Grid/List toggle, `Quick Peek`, and random discovery:
  ![Filtering projects in BenchBear Explorer](docs/screenshots/explorer-search.png)

* **Clean Project Pages** — Rendered hardware documentation with configs, media, and linked BOMs:
  ![Project documentation page in BenchBear](docs/screenshots/project-page.png)

* **Live Inventory Hub** — Multi-token search, sorting, locations, suppliers, BOMs, and Label Studio:
  ![BenchBear Live Inventory Hub](docs/screenshots/inventory-hub.png)

* **Clickable Part Detail Modal** — Saved product photo, zoomable pinout/wiring lightbox, scraped specs, timestamps, and quick `-1` / `+1` / `Print Label` actions:
  ![Part Detail Modal with Photo and Pinout Diagram](docs/screenshots/part-detail.png)

* **Add Part Modal, URL Scraper & Pack/Tax Calculator** — URL/HTML extraction, gallery + pinout picker, and final cost division:
  ![Add New Part modal with URL scraper and final cost calculator](docs/screenshots/add-part-modal.png)

* **Kodiak Compatibility** — Shared project page and `ProjectsWiki` pipeline:
  ![Kodiak project summary rendered inside BenchBear](docs/screenshots/kodiak-summary.png)

</details>

<div align="right"><a href="#readme-top">↑ Back to top</a></div>

---

## Install

### Prebuilt Releases

Download ready-to-run `v1.8.0` builds from the [**GitHub Releases**](https://github.com/Aureustaur/BenchBear/releases) page (see [release-notes/v1.8.0.md](release-notes/v1.8.0.md) for full release highlights):

| Platform | Asset | Install / Run |
| :--- | :--- | :--- |
| Windows x64 | [`benchbear-v1.8.0-windows-x86_64.zip`](https://github.com/Aureustaur/BenchBear/releases/download/v1.8.0/benchbear-v1.8.0-windows-x86_64.zip) | Extract, then run `benchbear.bat` (or `benchbear.exe serve`) |
| macOS Apple Silicon | [`benchbear-v1.8.0-macos-arm64.tar.gz`](https://github.com/Aureustaur/BenchBear/releases/download/v1.8.0/benchbear-v1.8.0-macos-arm64.tar.gz) | Extract, clear quarantine, then run `./wiki.sh start` |
| Arch Linux | [`benchbear-1.8.0-1-x86_64.pkg.tar.zst`](https://github.com/Aureustaur/BenchBear/releases/download/v1.8.0/benchbear-1.8.0-1-x86_64.pkg.tar.zst) | `sudo pacman -U benchbear-1.8.0-1-x86_64.pkg.tar.zst` |
| Debian / Ubuntu / Mint | [`benchbear_1.8.0_amd64.deb`](https://github.com/Aureustaur/BenchBear/releases/download/v1.8.0/benchbear_1.8.0_amd64.deb) | `sudo apt install ./benchbear_1.8.0_amd64.deb` |
| Fedora / RHEL / openSUSE | [`benchbear-1.8.0-1.x86_64.rpm`](https://github.com/Aureustaur/BenchBear/releases/download/v1.8.0/benchbear-1.8.0-1.x86_64.rpm) | `sudo dnf install ./benchbear-1.8.0-1.x86_64.rpm` |
| Portable Linux x86_64 | [`benchbear-v1.8.0-linux-x86_64.tar.gz`](https://github.com/Aureustaur/BenchBear/releases/download/v1.8.0/benchbear-v1.8.0-linux-x86_64.tar.gz) | Extract, then run `./wiki.sh start` |

### Browser Extension (optional)

[**Send to BenchBear**](extras/browser-extension/README.md) adds a toolbar button, a right-click item, and a configurable shortcut that sends the product page you are already viewing into **Add Part**. Firefox uses **Alt+Shift+B** by default; Chrome reserves that shortcut, so assign one at `chrome://extensions/shortcuts`. It reuses an open BenchBear tab instead of opening a new one, so filters and scroll position stay put, and it asks before replacing an unsaved part form.

Both browsers are supported. When the AMO signing secrets are configured, each release attaches a Mozilla-signed Firefox build (`.xpi`) plus a Chrome Web Store package (`.zip`); Chrome can also load the unpacked build for development. See [extras/browser-extension/README.md](extras/browser-extension/README.md) for install, build, and signing steps.

### Requirements

| Requirement | Needed for | Notes |
| :--- | :--- | :--- |
| **Windows 10/11 (x64)**, **macOS (arm64)**, or **Linux (x86_64)** | Everything | Prebuilt packages bundle SQLite inside `benchbear` — no `libsqlite3` install needed |
| **Python 3.9+** | Full Wiki (`wiki.sh` / `benchbear.bat`) | Not required if you only run standalone `benchbear serve` |
| **`mkdocs-material` + `pyyaml`** | Wiki frontend | Automatically installed into a local venv on first launch |
| **Rust 1.75+ & Cargo** | Building from source only | Not needed for prebuilt downloads |
| **`zbar` (`zbarimg`)** | *Optional.* 1D barcode decoding from photos | QR codes always decode natively via the built-in Rust decoder |
| **Ollama** | *Optional.* AI project summaries & Smart Tune | Never required for inventory, URL scraping, labels, or wiki browsing |

<details>
<summary><strong>Per-OS Setup Steps, Checksum Verification &amp; Optional zbar (Click to expand)</strong></summary>
<br />

#### Windows (x64)
1. Ensure **Python 3.9+** is installed with **Add python.exe to PATH** checked *(skip if running standalone `benchbear.exe serve`)*.
2. Extract `benchbear-v1.8.0-windows-x86_64.zip` into a folder such as `C:\Tools\BenchBear` (or a synced Nextcloud/OneDrive folder).
3. Double-click **`benchbear.bat`** (or run `.\benchbear.ps1 start` in PowerShell). If Windows SmartScreen warns on the unsigned binary, click **More info** -> **Run anyway**.
4. Open **`http://benchbear.localhost:8000`** (Wiki) or **`http://benchbear.localhost:8090`** (Inventory Hub). Stop with `Ctrl+C` or `.\benchbear.bat stop`.

#### macOS (Apple Silicon)
```bash
tar -xzf benchbear-v1.8.0-macos-arm64.tar.gz
cd benchbear-v1.8.0-macos-arm64
xattr -dr com.apple.quarantine .   # one-time step for unsigned binaries
brew install zbar                  # optional: 1D Code 128 photo fallback decoding
./wiki.sh start
```
Open **`http://benchbear.localhost:8000`**.

#### Arch Linux
```bash
sudo pacman -U benchbear-1.8.0-1-x86_64.pkg.tar.zst
sudo pacman -S zbar                # optional: 1D barcode photo decoding
sudo usermod -aG lp $USER          # optional: direct USB Phomemo printing without root
benchbear-wiki start
```
Installs `/usr/bin/benchbear`, `/usr/bin/benchbear-wiki` (writable user workspace at `~/.local/share/benchbear/workspace` or `$BENCHBEAR_HOME`), `/usr/share/benchbear/`, and `benchbear.desktop`.

#### Debian / Ubuntu / Linux Mint / Pop!_OS
```bash
sudo apt install ./benchbear_1.8.0_amd64.deb
sudo apt install zbar-tools python3-venv   # optional zbar + venv helper
sudo usermod -aG lp $USER                  # optional USB thermal printer access (re-login required)
benchbear-wiki start
```

#### Fedora / RHEL / openSUSE
```bash
sudo dnf install ./benchbear-1.8.0-1.x86_64.rpm       # Fedora / RHEL
# sudo zypper install ./benchbear-1.8.0-1.x86_64.rpm  # openSUSE
sudo dnf install zbar                                 # optional
sudo usermod -aG lp $USER                             # optional USB printer access
benchbear-wiki start
```

#### Portable Linux (x86_64)
Ideal for running directly inside a synced Nextcloud/Syncthing folder without system-wide install:
```bash
tar -xzf benchbear-v1.8.0-linux-x86_64.tar.gz
cd benchbear-v1.8.0-linux-x86_64
./wiki.sh start
```

#### Verify Download Checksums (`SHA256SUMS.txt`)
```bash
# Linux
sha256sum -c SHA256SUMS.txt --ignore-missing

# macOS
shasum -a 256 -c SHA256SUMS.txt 2>/dev/null | grep OK
```
```powershell
# Windows PowerShell
Get-FileHash .\benchbear-v1.8.0-windows-x86_64.zip -Algorithm SHA256
```

</details>

---

## Build from Source

Requires Rust 1.75+, Cargo, and Python 3.9+ (for the MkDocs Wiki frontend):

```bash
git clone https://github.com/Aureustaur/BenchBear.git
cd BenchBear
cargo test --locked
cargo build --release --locked
cp mkdocs.example.yml mkdocs.yml
./wiki.sh start
```

### Quick Start

1. Start BenchBear (`./wiki.sh start` from source/portable, `benchbear-wiki start` from `.deb`/`.rpm`/Arch, or `benchbear.bat` on Windows).
2. Open **`http://benchbear.localhost:8000`** for the full Wiki + Explorer, or **`http://benchbear.localhost:8090`** for the standalone Inventory Hub.
3. Stop anytime with `./wiki.sh stop`, `benchbear-wiki stop`, or `benchbear.bat stop`.
4. To run **only** the static Rust Inventory Hub without Python or MkDocs:
   ```bash
   benchbear serve --port 8090
   ```

On first launch, BenchBear seeds sample parts from `inventory/*.md` and sample BOMs from `projects/*.md` into `data/inventory.db` so you can test workflows immediately and replace them from the UI.

<div align="right"><a href="#readme-top">↑ Back to top</a></div>

---

## How to Use BenchBear

<details>
<summary><strong>1. Project Explorer &amp; Auto-Indexed Builds (Click to expand)</strong></summary>
<br />

Point BenchBear at one or more project folders in **Settings -> Wiki Project Folders** (type a path or click **Browse...** to pick one, and **Remove** to drop one), or create `~/.config/benchbear/wiki.toml`:

```toml
projects_dirs = ["~/Projects", "~/Nextcloud/Projects"]
```

When `./wiki.sh sync` or `./wiki.sh start` runs:
1. BenchBear scans every configured folder (duplicate folder names across roots are disambiguated automatically), generates a summary page for every folder that does not have one yet, and preserves your manual pages and `project_overrides.json` tweaks.
2. In the **Explorer** (`http://benchbear.localhost:8000`), press `/` to jump to search, filter by category pills, toggle Grid/List views, open **Quick Peek**, or click **Surprise Me** to revisit older builds.
3. Use **`+ Add Part`**, **`+ Add Location`**, **`+ Add Supplier`**, **`Quick Scan`**, **`Updates`**, or **`Open Inventory Studio`** right from the Explorer toolbar.
4. Open any project summary page and click **Export PDF** to download a formatted PDF of the article, or **Print** for a clean print layout.

</details>

<details>
<summary><strong>2. Adding Parts: URL Scraper, HTML Fallback, Dropdowns, Auto-SKU &amp; Duplicate Warnings (Click to expand)</strong></summary>
<br />

1. Click **`+ Add Part`** in the Inventory Hub or Explorer toolbar. BenchBear automatically assigns the next sequential SKU (`GET /api/parts/next-sku`) and keeps the SKU prefix synced as you switch categories (or click **Auto** anytime).
2. Paste a product URL (Amazon, Adafruit, SparkFun, LCSC, DigiKey, etc.) into **Import from Product URL** and click **`Fetch Info`** to extract a canonical URL, Supplier SKU, Name, Spec, Category, bullets, and gallery candidates (with likely pinouts flagged).
   - **Browser Page-Source Fallback:** If a store returns a CAPTCHA, `HTTP 202` WAF challenge, or empty metadata, BenchBear flags the block and opens **Paste HTML** automatically. Open the URL in your browser, press `Ctrl+U` -> `Ctrl+A` -> `Ctrl+C`, and paste into the box to extract title, specs, price, pack size, and images locally.
3. **Pick Photo & Pinout:** Click any gallery thumbnail to zoom full-size, then assign **`Photo`** and **`Pinout`** (or drag-and-drop / paste clipboard images). Files are saved locally under `data/images/`.
4. **Compute True Unit Cost:** Enter **Packs**, **Final Qty**, and **Final Cost ($ incl. tax)** to automatically calculate `Quantity` and exact per-unit `Unit Cost` (bidirectional sync).
5. **Dropdowns & Live Duplicate Guard:** Choose or inline-create (`+ Add new ...`) **Category**, **Location / Bin**, and **Primary Supplier**. As you type or import, `#pfDupBanner` checks SKU, normalized URL / Amazon ASIN, Supplier SKU, MPN, and IC model tokens (such as `BME280`, `ESP32-S3`, `PCM5102`, `RP2040`) and offers **`+ Add <qty> to Stock`**, **`Edit <SKU>`**, or **`Ignore & Keep as New`**.

</details>

<details>
<summary><strong>3. Searching, Sorting, Category Audit, Part Details &amp; Browser Exports (Click to expand)</strong></summary>
<br />

* **Multi-token Search & Persistent State:** Press `/` in the Inventory toolbar and type multi-word queries (`esp32 bluetooth spi`, `10k 0805`) across SKU, Name, Spec, full scraped Description, MPN, Supplier SKU, Category, Location, Notes, and Project tags. Sort by Date Added, Date Modified, SKU, Name, Quantity, or Value.
* **Audit Categories:** Click **Audit Categories** in the Inventory toolbar to re-evaluate existing parts, review flagged mismatches with classification reasons, override any target category via dropdown, and apply selected updates atomically.
* **Clickable Part Detail Modal:** Click any row or SKU in the Inventory Hub or Wiki category tables to view saved photos and zoomable pinouts, full description, timestamps, supplier/MPN links, recent movements, and instant `-1`, `+1`, `Print Label`, and `Edit Part` actions.
* **Browser Exports (`Export / Download`):** Download the full or currently filtered inventory as a single self-contained Markdown sheet (`benchbear-inventory-YYYY-MM-DD.md`), RFC 4180 CSV, or JSON snapshot, or click **Copy Markdown** for instant clipboard export.

</details>

<details>
<summary><strong>4. Locations, Bins, Suppliers, Valuation, Reorders &amp; Project BOMs (Click to expand)</strong></summary>
<br />

* **Locations & Bins:** Create bins with Area, Rack, Drawer, and Description (`BIN:BIN-A1`), view per-bin SKU counts and valuation, filter parts by bin, print single bin labels (with mini contents lists), or export multi-bin batch PDFs.
* **Suppliers & Reorder Lists:** Roll up total inventory value by **Category**, **Location**, and **Supplier** (with clickable drill-downs), track vendor lead times and alternate quotes, and generate supplier-grouped **Low-Stock Reorder** sheets.
* **Project BOMs & Atomic Deduction:** Add a `## BOM` block to any file in `projects/` using `` - `MCU-001` x1 `` syntax or manage BOMs in the **Project BOMs** tab. Inspect `READY` / `SHORTAGE` status, export BOM label PDFs, and click **Deduct Build** for an atomic all-or-nothing deduction logged to `data/audit.jsonl`.

</details>

<details>
<summary><strong>5. Label Studio, Custom Sizes (mm/in) &amp; Driverless Phomemo M110-M220 Setup (Click to expand)</strong></summary>
<br />

Open **Label Studio** (or click **Print Label** on any part or bin) to preview 1:1 labels in `combo` (QR + Code 128), `code128`, or `qr` styles and export **Vector PDF** (100% / Actual size, margins: None), **1:1 SVG**, **203-DPI PNG**, **Print HTML**, or **`.phomemo` ESC/POS** payloads.

| Preset ID | Physical Size | Common Use |
| :--- | :--- | :--- |
| `2x1` | `2.00" x 1.00"` (`50.8 x 25.4 mm`) | Standard 2"x1" thermal part/drawer label (default) |
| `2.25x1.25` | `2.25" x 1.25"` (`57.15 x 31.75 mm`) | Larger thermal part label with extra spec space |
| `ql62x29` | `62 x 29 mm` | Brother QL DK-1209 |
| `ql62x42` | `62 x 42 mm` | Brother QL bin label with contents list |
| `m110_40x30` | `40 x 30 mm` (`1.57" x 1.18"`) | Phomemo M110 / M120 / M220 starter roll |
| `m110_50x30` | `50 x 30 mm` (`1.97" x 1.18"`) | Phomemo M110 / M200 wide barcode label |
| `m110_40x20` | `40 x 20 mm` (`1.57" x 0.79"`) | Phomemo M110 drawer/organizer label |
| `m110_30x20` | `30 x 20 mm` (`1.18" x 0.79"`) | Phomemo M110 compact SMD bag label |
| `m110_50x80` | `50 x 80 mm` (`1.97" x 3.15"`) | Phomemo M110 / M200 tall bin & box label |
| **Custom (`mm` / `in`)** | Any `15.0 - 150.0 mm` width/height | Custom Width & Height in Label Studio (`mm` or `in` toggle) |

**Direct Phomemo Setup (no vendor app or CUPS driver needed):**
* **Linux (USB):** Connect via USB (`/dev/usb/lp0` or `/dev/ttyACM0`) and click **Refresh Devices**. If `writable: false`, add your user to `lp` (and `dialout` for `ttyACM*`): `sudo usermod -aG lp $USER`.
* **Linux (Bluetooth SPP):** Pair the printer and bind RFCOMM (`sudo rfcomm bind 0 AA:BB:CC:DD:EE:FF 1` -> `/dev/rfcomm0`).
* **macOS:** Pair in **System Settings -> Bluetooth** -> appears as `/dev/cu.M110-...`.
* **Windows:** Pair in **Bluetooth & devices**, check the **Outgoing** COM port under **More Bluetooth settings -> COM Ports** (`COM4`, `COM5`, etc.), and select it in Label Studio.

</details>

<details>
<summary><strong>6. Scanning Barcodes, Supplier Bags &amp; Checking for Updates (Click to expand)</strong></summary>
<br />

Use the **Scanner Bar** in the unified `.app-nav` row with a USB/Bluetooth keyboard-wedge scanner, **Camera Scan** (`benchbear.localhost` provides a secure context for `getUserMedia` with automatic server fallback), **Scan Image**, or `benchbear scan photo.png`:

* **Lookup / Jump** — Filters directly to the part or bin.
* **Check-In (+1)** — Adds `1` unit (or the exact bag quantity decoded from **DigiKey / Mouser ANSI MH10.8.2** or **LCSC** 2D distributor barcodes).
* **Check-Out (-1)** — Deducts `1` unit.
* **Move to Bin** — Reassigns the scanned part to the selected bin.
* **Inspect Bin** — Lists a bin's full contents and valuation.

**Checking for Updates:** Click **`Updates`** in the Explorer or Inventory Hub header (`GET /api/updates/check`), or run `benchbear check-update` / `./wiki.sh check-update` (`./wiki.sh update` pulls a clean git checkout, rebuilds `benchbear`, re-syncs, and restarts).

</details>

---

## Data Storage and Syncing

All user state lives cleanly in `data/`:

| Path | Contents |
| :--- | :--- |
| `data/inventory.db` | SQLite database (single source of truth) |
| `data/images/` | Local downloaded/uploaded Part Photos and Pinout Diagrams |
| `data/snapshot.json` | Full atomic JSON export, rewritten on every change |
| `data/audit.jsonl` | Append-only log of all stock movements |
| `data/labels/` | Batch/MCP-generated label files |

SQLite runs in `DELETE` journal mode with `FULL` synchronous writes, leaving zero `-wal` or `-shm` sidecar files so `inventory.db` stays a single self-contained file at rest for Nextcloud or Syncthing. Run BenchBear on one machine at a time and let sync finish before starting on another.

```bash
benchbear export                              # force snapshot.json + Markdown refresh
benchbear import-snapshot data/snapshot.json  # safely upsert snapshot into a fresh DB
```

`data/`, `mkdocs.yml`, and personal `docs/*.md` / `projects/*.md` pages are listed in `.gitignore` so private bench notes never leak into Git.

## Configuration

BenchBear loads the first config file it finds:
1. `WIKI_CONFIG` environment variable
2. `~/.config/benchbear/wiki.toml`
3. `./wiki.toml` (inside the BenchBear folder)
4. `~/.config/projects-parts-wiki/wiki.toml`
5. `~/.config/kodiak/wiki.toml` (Kodiak compatibility)

<details>
<summary><strong>Example wiki.toml &amp; Environment Variables (Click to expand)</strong></summary>
<br />

Copy [`config.example.toml`](config.example.toml) to `~/.config/benchbear/wiki.toml`:

```toml
site_name = "BenchBear"
projects_dirs = ["~/Projects"]   # one or more project folders (legacy projects_dir still works)
data_dir = "./data"
site_domain = "benchbear.localhost"

ollama_url = "http://127.0.0.1:11434"
ollama_model = "qwen2.5-coder:7b"

port_web = 8000
port_api = 8765
port_inventory = 8090

default_currency = "USD"
default_label_preset = "2x1"   # 2x1 | 2.25x1.25 | ql62x29 | ql62x42 | m110_40x30 | ...
overrides_file = "~/.config/benchbear/project_overrides.json"
slicebear_dir = "~/.config/slicebear"
```

| Variable | Overrides |
| :--- | :--- |
| `WIKI_CONFIG` | Config file path |
| `WIKI_ROOT` | BenchBear root folder |
| `WIKI_DATA_DIR` | `data_dir` |
| `SLICEBEAR_DIR` / `SLICEBEAR_CONFIG_DIR` | SliceBear config directory (`filament.toml` and printer profiles) |
| `BENCHBEAR_HOME` | System-installed Linux user workspace directory (`~/.local/share/benchbear/workspace`) |
| `BENCHBEAR_UI_HTML` | Optional disk path for live-reloading `src/ui_page.html` during UI development |
| `PROJECTS_DIRS` | `projects_dirs` (separated by `:` on Linux/macOS, `;` on Windows) |
| `PROJECTS_DIR` | Legacy single `projects_dir` (ignored when `projects_dirs` is set) |
| `WIKI_SITE_NAME` | `site_name` |
| `WIKI_DOMAIN` | `site_domain` (defaults to `benchbear.localhost`) |
| `WIKI_PORT_WEB` / `WIKI_PORT_API` / `WIKI_PORT_INVENTORY` | Service ports |
| `WIKI_CURRENCY` | `default_currency` |
| `WIKI_LABEL_PRESET` | `default_label_preset` |
| `OLLAMA_URL` / `OLLAMA_MODEL` | Optional local Ollama endpoint and model |

</details>

<div align="right"><a href="#readme-top">↑ Back to top</a></div>

---

## Command Reference

### Service Scripts (`./wiki.sh`, `benchbear-wiki`, `benchbear.bat`)

| Command | Description |
| :--- | :--- |
| `start` | Sync catalog & Markdown tables and launch Wiki (`:8000`), Sync API (`:8765`), and Inventory Hub (`:8090`) |
| `stop` / `restart` | Stop or restart all BenchBear background services (supports systemd user service) |
| `status` / `logs` / `daemon` | Inspect running services, tail logs, or run in foreground |
| `setup` | Install Python venv dependencies, optional custom `hosts`/port-80 setup, and `wiki` shell link |
| `sync` | Regenerate inventory Markdown tables and rebuild the Explorer catalog |
| `build [--project NAME \| --all]` | Generate AI project documentation pages via optional local Ollama |
| `build-rust` | Compile `benchbear` (`cargo build --release`) |
| `labels <args>` | Pass arguments through to `benchbear label` |
| `check-update` / `update` | Check GitHub Releases or pull clean source checkout, rebuild, re-sync, and restart |

<details>
<summary><strong>benchbear Rust CLI Reference (Click to expand)</strong></summary>
<br />

Global flags: `--wiki-root <PATH>` and `--data-dir <PATH>`.

| Command | Description |
| :--- | :--- |
| `benchbear serve [--host 127.0.0.1] [--port 8090]` | Run standalone Inventory Hub UI + REST API |
| `benchbear mcp` | Run 18-tool JSON-RPC 2.0 MCP server on stdin/stdout |
| `benchbear export [--format all\|snapshot\|markdown]` | Write `snapshot.json` and/or Markdown inventory tables |
| `benchbear import-snapshot <FILE>` | Merge/restore from a snapshot JSON file |
| `benchbear migrate-md` | Import new SKUs and BOMs from `inventory/*.md` and `projects/*.md` |
| `benchbear label --kind part\|bin --id <ID> [--barcode combo\|code128\|qr] [--preset <ID\|custom:WxH\|custom_in:WxH>] [--format svg\|pdf] --out <FILE>` | Render a 1:1 thermal label file |
| `benchbear scan <IMAGE>` | Decode 1D/2D barcodes from an image and resolve matching part or bin |
| `benchbear fetch-url <URL>` | Test scraping metadata, images, and pricing from a product URL |
| `benchbear check-update [--json]` | Check GitHub Releases against current version |
| `benchbear --version` | Print installed binary version |

</details>

## REST API

Base URL: `http://127.0.0.1:8090` (JSON responses unless noted; permissive CORS enabled for local loopback tools).

<details>
<summary><strong>Full REST API Endpoint Reference (Click to expand)</strong></summary>
<br />

| Method | Path | Description |
| :--- | :--- | :--- |
| `GET` | `/api/health` | Service status, DB path, record counts, `zbar_available` flag |
| `GET` | `/api/updates/check` | Check GitHub Releases for newer version metadata |
| `GET` / `POST` | `/api/parts` | List/search parts (`?q=&category=&location=&supplier=&low_stock=1&sort=...`) or create/upsert |
| `GET` | `/api/parts/next-sku` | Generate next sequential SKU for `?category=...` |
| `GET` | `/api/parts/audit-categories` | Audit all parts for likely category mismatches with explanations |
| `POST` | `/api/parts/reclassify` | Atomically apply reviewed category updates |
| `POST` | `/api/parts/fetch-url` | Scrape product URL (`{"url": "..."}`) or parse pasted browser HTML (`{"url": "...", "html": "..."}`, `8 MiB` body cap) |
| `GET` / `PUT` / `DELETE` | `/api/parts/{sku}` | Fetch detail (with supplier quotes & 50 movements), update, or delete part |
| `POST` / `GET` | `/api/parts/{sku}/image` & `/api/images/{filename}` | Persist or serve local part photos and pinouts in `data/images/` |
| `POST` | `/api/parts/{sku}/adjust` & `/api/parts/{sku}/move` | Adjust stock or move part to another bin |
| `POST` / `DELETE` | `/api/parts/{sku}/suppliers[/{id}]` | Manage alternate supplier quotes |
| `GET` / `POST` / `PUT` / `DELETE` | `/api/locations[/{code}]` | Manage storage bins (`/api/locations/{code}/parts` lists contents) |
| `GET` / `POST` / `PUT` / `DELETE` | `/api/suppliers[/{id}]` | Manage suppliers |
| `GET` / `POST` | `/api/boms` & `/api/boms/{slug}/deduct` | List, upsert, and atomically deduct project BOMs |
| `GET` | `/api/valuation`, `/api/reorder`, `/api/movements` | Valuation breakdowns, grouped low-stock reorders, and audit movements |
| `GET` | `/api/labels/presets` | List built-in label presets & dimensions |
| `GET` | `/api/labels/part/{sku}.{svg\|pdf\|html\|png\|phomemo}` | Render part label (`?barcode=&preset=&w_mm=&h_mm=&w_in=&h_in=`) |
| `GET` | `/api/labels/bin/{code}.{svg\|pdf\|html\|png\|phomemo}` | Render bin label with contents list |
| `POST` | `/api/labels/batch.pdf` | Generate multi-page PDF batch of part/bin labels |
| `GET` / `POST` | `/api/printers/phomemo/devices` & `/api/printers/phomemo/print` | Discover writable Phomemo USB/Bluetooth serial ports and print ESC/POS payloads |
| `POST` / `GET` | `/api/barcodes/decode` & `/api/barcodes/resolve?code=...` | Decode barcode images or resolve scanned payloads |
| `POST` | `/api/export` | Force rewrite of `snapshot.json` and Markdown tables |
| `GET` | `/api/export/download?format=md\|csv\|json` | Download single-file Markdown sheet, RFC 4180 CSV, or JSON snapshot (`?q=&category=&location=&supplier=&low_stock=&inline=1`) |
| `GET` | `/api/printing` | List spools (including `default_settings` & `machine_settings`), printers, jobs, summary, and SliceBear status (see [`3d_printing.md`](3d_printing.md)) |
| `POST` / `DELETE` | `/api/printing/filament[/{id}[/use\|/refill]]` | Create, update, use/refill, or delete filament spools and per-printer calibration |
| `POST` / `DELETE` | `/api/printing/machines[/{id}]` | Create, update, or delete 3D printer profiles |
| `POST` / `PUT` / `DELETE` | `/api/printing/jobs[/{id}[/status]]` | Create, update, transition status (with one-time spool deduction on `done`), or delete print jobs |
| `POST` | `/api/printing/slicebear/{sync\|resolve\|push}` | Manual two-way sync, conflict resolution, and `filament.toml` push with SliceBear |

</details>

---

## MCP Server & Kodiak Integration

`benchbear mcp` exposes 18 tools over Model Context Protocol stdio so local or external AI coding assistants (Antigravity, Claude Desktop, Kodiak, etc.) can inspect stock, read BOMs, log builds, and generate labels.

<details>
<summary><strong>MCP Client Configuration &amp; 18-Tool Reference (Click to expand)</strong></summary>
<br />

Example [`configs/mcp_config.json`](configs/mcp_config.json):

```json
{
  "mcpServers": {
    "benchbear": {
      "command": "/path/to/benchbear",
      "args": ["--wiki-root", "/path/to/BenchBear", "mcp"]
    }
  }
}
```

| Tool | Purpose |
| :--- | :--- |
| `search_parts` | Search parts across names, specs, descriptions, categories, bins, or suppliers |
| `get_part` | Inspect full part details, supplier quotes, and recent movements |
| `add_part` / `update_part` | Create or update part records |
| `adjust_stock` | Increment or decrement quantity with cost and reason |
| `move_part` | Reassign part bin location |
| `list_locations` / `upsert_location` | List or create/update storage bins |
| `list_suppliers` / `upsert_supplier` / `add_part_supplier` | Manage vendors and price quotes |
| `get_valuation` | Rollup valuation by category, bin, and supplier |
| `get_reorder_list` | Low-stock items grouped by vendor |
| `read_project` / `check_bom` / `deduct_bom` | Inspect project BOM readiness and deduct builds |
| `generate_label` | Render labels (preset or custom `width_mm`/`height_mm`) into `data/labels/` |
| `decode_barcode` | Decode barcode images and resolve inventory records |

</details>

### Kodiak Compatibility

BenchBear retains 100% compatibility with Kodiak (`~/.config/kodiak/wiki.toml`, shared ports, and shared project page pipeline). To sync updates back into a Kodiak checkout (`Kodiak/BenchBear/`):

```bash
./scripts/sync_to_kodiak.sh --dry-run /path/to/Kodiak/BenchBear   # preview changes
./scripts/sync_to_kodiak.sh /path/to/Kodiak/BenchBear
```

See [MIGRATION.md](MIGRATION.md) and [`scripts/dev_sync.sh`](scripts/dev_sync.sh) for details.

<div align="right"><a href="#readme-top">↑ Back to top</a></div>

---

## FAQ

<details>
<summary><strong>Does BenchBear require AI, an account, or cloud connectivity?</strong></summary>
<br />

No. Inventory management, BOM deduction, URL/HTML extraction, thermal label generation, Phomemo printing, barcode scanning, and MkDocs browsing all run 100% locally with zero accounts or telemetry. Ollama (for optional wiki summaries) and the stdio MCP server are opt-in tools you connect yourself, and the GitHub Releases update check only runs when you trigger it.

</details>

<details>
<summary><strong>How do I sync BenchBear across computers with Nextcloud or Syncthing?</strong></summary>
<br />

Keep the entire BenchBear folder (or `data/` plus `inventory/` and `projects/`) inside your synced folder. `data/inventory.db` uses SQLite `DELETE` journal mode with `FULL` synchronous writes so there are no lingering `-wal`/`-shm` sidecars at rest. Stop BenchBear on one machine and wait for file sync to finish before starting it on another.

</details>

<details>
<summary><strong>What happens when an online store blocks URL scraping?</strong></summary>
<br />

When **Fetch Info** encounters a CAPTCHA, `HTTP 202` WAF challenge, or stripped metadata, BenchBear flags the block and opens the **Paste HTML** box automatically. Open the product URL in your normal browser, copy the page source (`Ctrl+U` -> `Ctrl+A` -> `Ctrl+C`), and paste it into BenchBear to parse title, specs, price, pack size, and images locally.

</details>

<details>
<summary><strong>Why does my Phomemo thermal printer show Permission Denied on Linux?</strong></summary>
<br />

USB printer class nodes (`/dev/usb/lp*`) and serial nodes (`/dev/ttyACM*`) normally require `lp` or `dialout` group membership. Run `sudo usermod -aG lp,dialout $USER`, log out and back in, and click **Refresh Devices** in Label Studio.

</details>

<details>
<summary><strong>Can I use BenchBear alongside ImageBear, InkBear, CutBear, and Kodiak?</strong></summary>
<br />

Yes. BenchBear keeps your hardware BOMs, pinouts, and bin labels organized in one folder while [ImageBear](https://github.com/Aureustaur/ImageBear), [InkBear](https://github.com/Aureustaur/InkBear), and [CutBear](https://github.com/Aureustaur/CutBear) handle artwork, illustration, and vinyl cutting — and Kodiak compatibility remains built in via `MIGRATION.md` and `scripts/sync_to_kodiak.sh`.

</details>

## Troubleshooting

<details>
<summary><strong>Troubleshooting Reference &amp; Roadmap (Click to expand)</strong></summary>
<br />

| Problem | Fix |
| :--- | :--- |
| `Address already in use` | Ports 8000, 8765, or 8090 are occupied. Run `./wiki.sh stop` / `benchbear.bat stop`, or change ports in `wiki.toml`. |
| Windows SmartScreen / macOS Gatekeeper blocks launch | On Windows: **More info -> Run anyway**. On macOS: `xattr -dr com.apple.quarantine .` inside the extracted folder. |
| Inventory tab in Wiki is blank | Check that the Rust backend (`:8090`) is running (`./wiki.sh status` or `http://benchbear.localhost:8090`). |
| `MkDocs was not found` | Run `./wiki.sh setup` or regenerate the venv, or `pip install mkdocs-material pyyaml`. |
| Phomemo printer shows Permission Denied on Linux | Run `sudo usermod -aG lp $USER` (for `/dev/usb/lp*`), log out and back in, then click **Refresh Devices**. |
| Phomemo Bluetooth port not found | Linux: bind RFCOMM (`sudo rfcomm bind 0 <MAC> 1` -> `/dev/rfcomm0`). macOS: pair in System Settings -> `/dev/cu.*`. Windows: pair in Bluetooth settings -> Outgoing COM port (`COM3`, `COM4`, etc.). |
| Camera Scan button does nothing | Browsers restrict cameras to secure contexts: open `http://benchbear.localhost:8000` (not a LAN IP). |
| Images decode QR but not Code 128 | Install `zbar` (`zbar-tools` on Debian/Ubuntu, `zbar` on Arch/Fedora/macOS) and confirm `"zbar_available": true` on `/api/health`. |
| Store URL fetch returns bot check / empty metadata | Open the URL in your browser, press `Ctrl+U` -> `Ctrl+A` -> `Ctrl+C`, and paste into the **Paste HTML** box. |
| Manual edits to `inventory/*.md` are overwritten | After initial import, `data/inventory.db` is the source of truth. Edit parts via UI/API/MCP, or run `benchbear migrate-md` for new SKUs. |

### Roadmap
* Direct CUPS integration for Brother QL / Zebra network printers
* Multi-label Avery-style sheet layouts (Letter / A4 PDFs)
* Optional live supplier API lookups (DigiKey, Mouser, LCSC stock & pricing)
* Multi-location split stock quantities per part

</details>

---

## Contributing

Bug reports, hardware label profiles, and pull requests are welcome at [github.com/Aureustaur/BenchBear](https://github.com/Aureustaur/BenchBear).

1. Fork the repository and create a feature branch.
2. Keep emojis out of source code, scripts, UI strings, and documentation.
3. Run `cargo test --locked` (and `node --check` on UI scripts when touching `src/ui_page.html` or `docs/extra.js`) before opening a Pull Request against `main`.

## Security and Privacy

BenchBear has no account system, telemetry, or cloud backend. All HTTP services (`:8000`, `:8765`, `:8090`) bind to loopback by default, the URL scraper enforces strict SSRF checks blocking local/private/CGNAT/ULA addresses, and the on-demand GitHub Releases check sends no inventory or project data.

Report a suspected vulnerability privately through [GitHub Security Advisories](https://github.com/Aureustaur/BenchBear/security/advisories/new). See [SECURITY.md](SECURITY.md) for supported versions and scope.

---

## License & Acknowledgements

Copyright © 2026 **Morgan Lowe** (Aureus K'Tharr). Licensed under the **[GNU General Public License v3.0](LICENSE)** (`GPL-3.0-only`).

<details>
<summary><strong>View Full Acknowledgements, AI Collaborators &amp; Open-Source Stack (Click to expand)</strong></summary>
<br />

### Primary Author & Systems Architecture
* **Morgan Lowe** — Creator, systems architecture, workbench data model, thermal label engine, multi-platform packaging, and engineering direction.
* **Aureus K'Tharr** — Testing, packaging, and UI engineering.

### AI Model Collaborators
*Note: BenchBear runs fully offline without AI; local Ollama summaries and the stdio MCP server are optional user-configured tools. The models below assisted during development and verification.*

* **Google Gemini Models** — Google Antigravity agentic orchestration, Gemini Pro and Gemini Flash for architectural reasoning, feature design, and verification workflows.
* **OpenAI ChatGPT & Codex CLI** — Systems engineering, scraper hardening, refactoring, and core implementation.
* **Anthropic Claude Models** — Deep analytical reasoning, architectural synthesis, and test scaffolding.
* **Proton Lumo** — Privacy-first collaborative peer and debugging partner.
* **Local Ollama Models** — `llama3.2:3b`, `qwen2.5-coder:7b`, and `qwen2.5-coder:14b` running offline on local hardware for code review, test scaffolding, and syntax verification.

### Core Technologies, Languages & Runtimes
* **Rust Ecosystem:** [Rust](https://www.rust-lang.org/), `axum`, `tokio`, `rusqlite` (bundled SQLite), `reqwest` (`rustls-tls`), `qrcode`, `rqrr`, `image`, `clap`, `serde` & `serde_json`, `toml`, `tower-http`, `regex`, `chrono`, and `anyhow`.
* **Wiki & Platform Packaging:** [MkDocs Material](https://squidfunk.github.io/mkdocs-material/), Python 3, Debian (`dpkg-deb`), RPM (`rpmbuild`), Arch Linux (`makepkg`), Windows (`.zip`), macOS (`.tar.gz`), and GitHub Actions.

### Reference Dev Machine ("Frank")
| Component | Specification |
| :--- | :--- |
| **System** | ASUS ProArt PX13 (13-inch laptop) |
| **CPU** | AMD Ryzen AI 9 HX 370 (12 cores / 24 threads, Radeon 890M iGPU) |
| **GPU** | NVIDIA GeForce RTX 4050 Laptop GPU (6 GB VRAM) |
| **Memory** | 32 GB System RAM |
| **Storage** | 2 TB NVMe SSD |
| **Operating System** | CachyOS Linux (Arch-based, KDE Plasma) |

</details>

<div align="center">
  <br />
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/bear-built-logo-dark.png" />
    <source media="(prefers-color-scheme: light)" srcset="assets/bear-built-logo-light.png" />
    <img src="assets/bear-built-logo-dark.png" alt="Bear Built" width="180" />
  </picture>
  <p><strong>Created and Engineered by Aureus K'Tharr</strong></p>
  <p><a href="#readme-top">↑ Back to top</a></p>
</div>
