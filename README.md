# BenchBear

**A local-first workbench wiki: your hardware projects, parts inventory, pinouts, storage bins, suppliers, unit costs, and scannable thermal labels in one portable folder.**

BenchBear pairs a [MkDocs Material](https://squidfunk.github.io/mkdocs-material/) project wiki with a single static Rust binary that tracks every component on your bench: where it lives, who sells it, what it actually cost (pack-split and tax-adjusted), which project BOMs need it, and when to reorder. It generates crisp Code 128 and QR labels, prints directly to cheap **Phomemo M110 / M120 / M200 / M220** thermal printers without vendor cloud apps, and reads labels or supplier bags back via USB scanner, webcam, or photo.

Everything stays in plain files inside one folder (SQLite DB, JSON snapshot, Markdown tables, and local photos/pinouts), so you can sync your entire workshop between computers using Nextcloud, Syncthing, or any drive.

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
![Version](https://img.shields.io/badge/version-1.2.0-orange)
![Rust](https://img.shields.io/badge/Rust-2021-informational)
![Platforms](https://img.shields.io/badge/platforms-Windows%20x64%20%7C%20macOS%20Apple%20Silicon%20%7C%20Arch%20%7C%20Deb%20%7C%20RPM-success)

![BenchBear Project Explorer](docs/screenshots/project-explorer.png)

---

## Contents

- [Inspiration and Philosophy](#inspiration-and-philosophy)
- [Visual Tour and Features](#visual-tour-and-features)
- [How It Fits Together](#how-it-fits-together)
- [Requirements](#requirements)
- [Installation](#installation)
  - [Windows (x64)](#windows-x64)
  - [macOS (Apple Silicon)](#macos-apple-silicon)
  - [Arch Linux](#arch-linux)
  - [Debian / Ubuntu / Linux Mint / Pop!_OS](#debian--ubuntu--linux-mint--pop_os)
  - [Fedora / RHEL / openSUSE](#fedora--rhel--opensuse)
  - [Portable Linux (x86_64)](#portable-linux-x86_64)
  - [Verify Download Checksums](#verify-download-checksums)
  - [Build from Source](#build-from-source)
- [Quick Start](#quick-start)
- [How to Use BenchBear (Step-by-Step)](#how-to-use-benchbear-step-by-step)
  - [1. Project Explorer and Auto-Indexed Builds](#1-project-explorer-and-auto-indexed-builds)
  - [2. Adding Parts via Product URL, Pack Pricing, Photos, and Pinouts](#2-adding-parts-via-product-url-pack-pricing-photos-and-pinouts)
  - [3. Searching, Sorting, and Inspecting Part Details](#3-searching-sorting-and-inspecting-part-details)
  - [4. Locations, Bins, Suppliers, Valuation, and Reorders](#4-locations-bins-suppliers-valuation-and-reorders)
  - [5. Project BOMs and Atomic Build Deduction](#5-project-boms-and-atomic-build-deduction)
  - [6. Label Studio, Custom Sizes (mm/in), and Driverless Phomemo Printing](#6-label-studio-custom-sizes-mmin-and-driverless-phomemo-printing)
  - [7. Scanning Barcodes and Supplier Bags](#7-scanning-barcodes-and-supplier-bags)
  - [8. Checking for Updates](#8-checking-for-updates)
- [Data Storage and Syncing Between Machines](#data-storage-and-syncing-between-machines)
- [Configuration](#configuration)
- [Command Reference](#command-reference)
- [REST API](#rest-api)
- [MCP Server (AI Assistants)](#mcp-server-ai-assistants)
- [Kodiak Integration](#kodiak-integration)
- [Repository Layout](#repository-layout)
- [Development](#development)
- [Troubleshooting](#troubleshooting)
- [Roadmap](#roadmap)
- [License](#license)

---

## Inspiration and Philosophy

Every hardware builder eventually hits the same wall:

- A drawer full of ESP32 boards, buck converters, and JST connectors with no idea how many are left or what bin holds the rest.
- Past Amazon, AliExpress, DigiKey, or LCSC orders buried across emails where a 3-pack on sale plus tax leaves you guessing what a single board actually cost for a project BOM.
- Random `pinout.png` screenshots scattered in `Downloads` because you got tired of hunting for which GPIO is SPI CS on that specific devkit six months later.
- Expensive or proprietary mobile label apps that force accounts, lock templates, or barely support Linux/desktop workflows even though 203-DPI thermal printers like the **Phomemo M110** cost ~\$30.
- Cloud inventory SaaS tools that break offline and hide your data behind someone else's database.

**BenchBear grew out of [Kodiak](https://github.com/morganlowe/BenchBear#kodiak-integration)'s local `ProjectsWiki`** with a simple goal: give hardware engineers, makers, repair techs, and small studios one self-hosted workbench that combines **live project documentation** with **physical bench inventory** — offline by default, fast, scriptable, and portable across Windows, macOS, and Linux.

Core principles:
1. **Local-first and one-folder portable**: No cloud accounts or external DB servers. State is plain files in `data/` alongside generated Markdown tables.
2. **Optional AI, never mandatory AI**: Everything works without AI. Connect local Ollama for automated project write-ups and Smart Tune edits if you want them.
3. **Real parts, real prices, real pinouts**: Paste a store URL to pull descriptions, photos, candidate pinout diagrams, and split pack/tax totals into exact unit costs.
4. **Driverless desktop thermal printing**: Generate exact-mm/inch Code 128 + QR labels and talk straight to Phomemo M110/M120/M200/M220 printers over USB or Bluetooth serial without installing phone apps.

---

## Visual Tour and Features

### Project Explorer and Search
Automatically scans your workspace folders, categorizes builds (`Hardware & Electronics`, `Embedded & Firmware`, `Software & Tools`, `Robotics & Mechanical`, `Audio & Media`, `General & Prototypes`), and gives instant filtering, sorting, grid/list toggle, `Quick Peek` previews, and random discovery.

![Filtering projects in BenchBear Explorer](docs/screenshots/explorer-search.png)

### Clean Project Pages
Each folder in `projects_dir` renders into a clean documentation page showing summaries, hardware configurations, media, and BOM links. With local Ollama enabled, BenchBear synthesizes readable overviews automatically while preserving manual edits in `project_overrides.json`.

![Project documentation page in BenchBear](docs/screenshots/project-page.png)

### Live Inventory, Locations, Suppliers, and Barcodes
The embedded (or standalone fullscreen) **Inventory Hub** tracks SKUs, total units, total valuation, low-stock warnings, locations/bins, supplier quotes, project BOMs, and Label Studio — complete with multi-token search across names, specs, and scraped descriptions, plus sorting by Date Added, Date Modified, SKU, Name, Quantity, or Value.

![BenchBear Live Inventory Hub](docs/screenshots/inventory-hub.png)

### Clickable Part Detail Modal (Photos and Zoomable Pinouts)
Click any SKU or part name anywhere in the Inventory Hub or generated Wiki category tables to open a clean detail view with your saved **Part Photo**, zoomable **Pinout / Wiring Diagram**, scraped specs and full description, timestamps, supplier SKU/MPN, product links, and quick `-1` / `+1` / `Print Label` / `Edit Part` actions.

![Part Detail Modal with Photo and Pinout Diagram](docs/screenshots/part-detail.png)

### URL Scraper, Gallery Picker, and Pack/Tax Unit Cost Calculator
Paste a link from Amazon, Adafruit, SparkFun, LCSC, DigiKey, or general stores to extract the title, shortened canonical URL, supplier SKU, bullet descriptions, product gallery candidates (automatically flagging likely pinouts), and pack pricing. Enter **Packs**, **Final Qty**, and **Final Cost ($ incl. tax)** to automatically compute your real per-unit price.

![Add New Part modal with URL scraper and final cost calculator](docs/screenshots/add-part-modal.png)

### Feature Highlights at a Glance
- **Project Wiki**: MkDocs Material site with auto-discovered workspaces, per-project overrides, optional Ollama summaries, Smart Tune live AI editing, and auto-generated Inventory category pages.
- **Inventory & Scraped Details**: SKUs, categories, specs, full searchable descriptions, local photos (`data/images/`), pinouts, stock counters, min-stock thresholds, supplier quotes, and append-only audit logs (`data/audit.jsonl`).
- **Costs & Reorders**: Extended value rolled up by category, bin, and supplier; grouped **Low-Stock Reorder** sheets with estimated totals.
- **Project BOMs**: Reads `` `SKU` xN `` directly from project Markdown or UI BOM editor, calculates READY/SHORTAGE status, and deducts full builds atomically.
- **Barcodes & Thermal Labels**: Pure-Rust ISO/IEC 15417 Code 128 + QR generator outputting 1:1 SVG, vector PDF, 203-DPI PNG, print HTML, and raw `.phomemo` ESC/POS (`GS v 0`) payloads.
- **Custom Sizes & Direct Phomemo Printing**: Presets for 2"x1", 2.25"x1.25", Brother QL (`62x29`, `62x42`), and **Phomemo M110/M120/M200/M220** (`40x30`, `50x30`, `40x20`, `30x20`, `50x80` mm) plus arbitrary custom `mm` or `inch` sizes, printed straight over USB or Bluetooth COM/TTY without proprietary vendor drivers.
- **Barcode Scanning**: USB/Bluetooth keyboard-wedge scanners, browser webcam scanning (with server fallback for Firefox/Linux), image file upload, CLI scan, and automatic parsing of **DigiKey / Mouser** (ANSI MH10.8.2) and **LCSC** bag 2D codes.
- **REST API & 18-Tool MCP Server**: Automate or connect AI coding assistants (Kodiak, Claude Desktop, Antigravity) over stdio MCP or local HTTP JSON.

---

## How It Fits Together

```mermaid
flowchart LR
    subgraph Browser
        W["Project Wiki<br/>:8000"]
        H["Inventory Hub<br/>:8090"]
    end
    W -- "embeds" --> H
    W --> M["MkDocs Material"]
    W --> S["Sync API (Python)<br/>:8765"]
    H --> B["benchbear (Rust)<br/>REST + UI + labels + scraper + Phomemo"]
    B --> DB[("data/inventory.db<br/>SQLite (bundled)")]
    B --> IMG["data/images/<br/>Photos & Pinouts"]
    B --> SNAP["data/snapshot.json"]
    B --> MD["inventory/*.md<br/>docs/inventory/*.md"]
    MD --> M
    AI["AI assistant"] -- "MCP stdio" --> B
```

| Service | Default address | What it does |
|---|---|---|
| MkDocs Material | `http://benchbear.localhost:8000` (or `http://127.0.0.1:8000`) | Project wiki, Explorer UI, and generated inventory pages |
| Sync API | `http://benchbear.localhost:8765` | Catalog refresh, AI Smart Tune edits, project asset serving |
| `benchbear` | `http://benchbear.localhost:8090` | Inventory Hub UI, REST API, Label Studio, Phomemo print, barcode decoder |

Using **`benchbear.localhost`** works automatically under RFC 6761 on Windows, macOS, and Linux with zero `hosts` file edits, and modern browsers treat `.localhost` as a secure context so camera barcode scanning works over plain HTTP.

---

## Requirements

| Requirement | Needed for | Notes |
|---|---|---|
| **Windows 10/11 (x64)**, **macOS (Apple Silicon arm64)**, or **Linux (x86_64)** | Everything | Prebuilt release packages ship static SQLite inside `benchbear` — no `libsqlite3` runtime install needed |
| **Python 3.9+** | Full Wiki (`wiki.sh` / `benchbear.bat`) | Not required if you only run standalone `benchbear serve` |
| **`mkdocs-material` + `pyyaml`** | Wiki frontend | Automatically installed into a local venv on first launch |
| **Rust 1.75+ & Cargo** | Building from source only | Not needed for prebuilt downloads |
| **`zbar` (`zbarimg`)** | *Optional.* 1D barcode decoding from photos | QR codes always decode natively via the built-in Rust decoder |
| **Ollama** | *Optional.* AI project summaries & Smart Tune | Never required for standalone inventory, URL scraping, labels, or wiki browsing |

Optional `zbar` install commands:
- Debian / Ubuntu: `sudo apt install zbar-tools`
- Arch Linux: `sudo pacman -S zbar`
- Fedora: `sudo dnf install zbar`
- macOS: `brew install zbar`

---

## Installation

Download the package for your operating system from the **[BenchBear Releases Page](https://github.com/morganlowe/BenchBear/releases)** (see [release-notes/v1.1.0.md](release-notes/v1.1.0.md) for the full release write-up).

### Windows (x64)

**Asset:** `benchbear-v1.1.0-windows-x86_64.zip`

1. Make sure **Python 3.9+** is installed (during Python setup, check **Add python.exe to PATH**). *(Skip Python if you only want the standalone Inventory Hub via `benchbear.exe serve`.)*
2. Right-click `benchbear-v1.1.0-windows-x86_64.zip` -> **Extract All...** into a folder such as `C:\Tools\BenchBear` (or a synced Nextcloud/OneDrive folder).
3. Double-click **`benchbear.bat`** (or run `.\benchbear.ps1 start` from PowerShell).
   - If Windows SmartScreen warns about an unrecognized app (the binary is self-signed/unsigned), click **More info** -> **Run anyway**.
   - On first run, BenchBear automatically creates a private Python virtual environment at `%LOCALAPPDATA%\benchbear\venv` and installs `mkdocs-material` and `pyyaml`.
4. Open **`http://benchbear.localhost:8000`** (Wiki) or **`http://benchbear.localhost:8090`** (Inventory Hub).
5. Press `Ctrl+C` in the terminal window or run `.\benchbear.bat stop` to shut down cleanly.

### macOS (Apple Silicon)

**Asset:** `benchbear-v1.1.0-macos-arm64.tar.gz`

1. Extract the archive and enter the folder:
   ```bash
   tar -xzf benchbear-v1.1.0-macos-arm64.tar.gz
   cd benchbear-v1.1.0-macos-arm64
   ```
2. Remove the macOS Gatekeeper quarantine flag on the unsigned binary (one-time step):
   ```bash
   xattr -dr com.apple.quarantine .
   ```
3. *(Optional)* Install `zbar` if you want 1D Code 128 photo/webcam fallback decoding:
   ```bash
   brew install zbar
   ```
4. Launch BenchBear (auto-provisions a local Python venv for MkDocs if needed):
   ```bash
   ./wiki.sh start
   ```
5. Open **`http://benchbear.localhost:8000`** in Safari, Firefox, or Chrome.

### Arch Linux

**Asset:** `benchbear-1.1.0-1-x86_64.pkg.tar.zst`

1. Install the package with `pacman`:
   ```bash
   sudo pacman -U benchbear-1.1.0-1-x86_64.pkg.tar.zst
   ```
   *(Optional)* Install `zbar` for 1D barcode photo decoding: `sudo pacman -S zbar`
2. What gets installed:
   - `/usr/bin/benchbear` (static Rust binary)
   - `/usr/bin/benchbear-wiki` (manages your writable user workspace at `~/.local/share/benchbear/workspace`, or `$BENCHBEAR_HOME`)
   - `/usr/share/benchbear/` (scripts, templates, sample starter data)
   - Desktop application launcher (`benchbear.desktop`)
3. Start BenchBear:
   ```bash
   benchbear-wiki start
   ```
4. Open **`http://benchbear.localhost:8000`**.
5. *(Optional)* For direct USB Phomemo printing without root, add your user to the `lp` group and re-login: `sudo usermod -aG lp $USER`.

### Debian / Ubuntu / Linux Mint / Pop!_OS

**Asset:** `benchbear_1.1.0_amd64.deb`

1. Install the `.deb` package:
   ```bash
   sudo apt install ./benchbear_1.1.0_amd64.deb
   ```
   *(Optional)* Install `zbar` and `python3-venv`: `sudo apt install zbar-tools python3-venv`
2. Start BenchBear (creates your writable workspace under `~/.local/share/benchbear/workspace`):
   ```bash
   benchbear-wiki start
   ```
3. Open **`http://benchbear.localhost:8000`**.
4. *(Optional)* Grant USB printer permissions once if using USB thermal printers: `sudo usermod -aG lp $USER` (then log out and back in).

### Fedora / RHEL / openSUSE

**Asset:** `benchbear-1.1.0-1.x86_64.rpm`

1. Install the RPM package:
   ```bash
   # Fedora / RHEL:
   sudo dnf install ./benchbear-1.1.0-1.x86_64.rpm

   # openSUSE:
   sudo zypper install ./benchbear-1.1.0-1.x86_64.rpm
   ```
   *(Optional)* Install `zbar`: `sudo dnf install zbar`
2. Start BenchBear:
   ```bash
   benchbear-wiki start
   ```
3. Open **`http://benchbear.localhost:8000`**.
4. *(Optional)* For direct USB printer access: `sudo usermod -aG lp $USER`.

### Portable Linux (x86_64)

**Asset:** `benchbear-v1.1.0-linux-x86_64.tar.gz`

Ideal if you do not want system-wide installation or want the binary, wiki scripts, and `data/` folder inside a synced Nextcloud/Syncthing directory:

```bash
tar -xzf benchbear-v1.1.0-linux-x86_64.tar.gz
cd benchbear-v1.1.0-linux-x86_64
./wiki.sh start
```

Open **`http://benchbear.localhost:8000`**.

### Verify Download Checksums

Download `SHA256SUMS.txt` alongside your release package and verify:

```bash
# Linux
sha256sum -c SHA256SUMS.txt --ignore-missing

# macOS
shasum -a 256 -c SHA256SUMS.txt 2>/dev/null | grep OK
```

```powershell
# Windows PowerShell
Get-FileHash .\benchbear-v1.1.0-windows-x86_64.zip -Algorithm SHA256
# Compare output Hash with the matching line in SHA256SUMS.txt
```

### Build from Source

Requires Rust 1.75+, Cargo, and Python 3.9+:

```bash
git clone https://github.com/morganlowe/BenchBear.git
cd BenchBear
cargo build --release
cp mkdocs.example.yml mkdocs.yml
./wiki.sh start
```

---

## Quick Start

1. Start BenchBear (`./wiki.sh start` from a source/portable folder, `benchbear-wiki start` from `.deb`/`.rpm`/Arch, or `benchbear.bat` on Windows).
2. Open:
   - **Full Wiki + Explorer:** `http://benchbear.localhost:8000`
   - **Standalone Inventory Hub:** `http://benchbear.localhost:8090`
3. Stop anytime with `./wiki.sh stop`, `benchbear-wiki stop`, or `benchbear.bat stop`.
4. To launch **only** the fast Rust Inventory Hub without MkDocs or Python:
   ```bash
   benchbear serve --port 8090
   ```

On first launch, BenchBear seeds sample parts from `inventory/*.md` and sample BOMs from `projects/*.md` into `data/inventory.db` so you can explore right away, then delete or replace them from the UI.

---

## How to Use BenchBear (Step-by-Step)

### 1. Project Explorer and Auto-Indexed Builds

Point BenchBear at your projects directory by creating `~/.config/benchbear/wiki.toml`:

```toml
projects_dir = "~/Projects"
```

When `./wiki.sh sync` or `./wiki.sh start` runs:
1. BenchBear scans `projects_dir`, generates a summary page for every folder that does not have one yet, and preserves your existing manual pages and `project_overrides.json` tweaks.
2. In the **Explorer** home page (`http://benchbear.localhost:8000`), press `/` to jump to the search bar, filter by category pills, switch between Grid and List layouts, sort by Created/Modified/Name, open **Quick Peek** for instant summaries, or click **Surprise Me** to revisit old forgotten builds.
3. Click **`+ Add Part`**, **`+ Add Location`**, **`+ Add Supplier`**, **`Quick Scan`**, **`Updates`**, or **`Open Inventory Studio`** right from the Explorer toolbar.

### 2. Adding Parts via Product URL, Browser HTML Fallback, Pack Pricing, Photos, and Pinouts

1. Click **`+ Add Part`** in the Inventory Hub (or Explorer toolbar).
2. Paste a product link (Amazon, Adafruit, SparkFun, LCSC, DigiKey, etc.) into **Import from Product URL** and click **`Fetch Info`**.
3. BenchBear fetches and normalizes the listing:
   - Shortens cluttered URLs (e.g., `amazon.com/.../dp/B0CKXJLP4B` tracking params -> clean canonical `/dp/...` URL + Supplier SKU).
   - Populates **Part Name**, **Value / Spec**, **Category**, **Supplier**, multi-bullet **Description**, and **Product Gallery Candidates**.
   - **Browser Page-Source Fallback (for bot-gated stores):** If a store returns a CAPTCHA shell, `HTTP 202` WAF challenge, or empty metadata, BenchBear flags the block and opens the **Paste HTML** box automatically. Open the product URL in your own browser, press `Ctrl+U` -> `Ctrl+A` -> `Ctrl+C`, and paste into the box to extract title, specs, price, pack size, and images locally.
4. **Pick Photo & Pinout Diagram:**
   - Gallery thumbnails with labels like `pinout` or `wiring` are highlighted automatically.
   - Click any thumbnail to **zoom in full-size** and read tiny pin labels.
   - Click **`Photo`** on your preferred product shot and **`Pinout`** on the wiring/GPIO diagram (or upload local PNG/JPG/WebP files). BenchBear downloads and stores them locally under `data/images/` so they work offline forever.
5. **Compute True Unit Cost from Packs & Tax:**
   - Suppose you bought **2 packs** of 3 ESP32 boards (`Final Qty = 6`) and paid **$40.25** including shipping/tax (`Final Cost = 40.25`).
   - Enter those values in **Packs / Final Qty / Final Cost ($ incl. tax)**: BenchBear automatically sets `Quantity = 6` and divides `Unit Cost = $6.71` (`40.25 / 6`), even if the listing price changed or had a coupon.
6. Enter a **Location / Bin** (typing a new bin code like `BIN-A1` auto-creates the bin) and click **`Save Part`**.

### 3. Searching, Sorting, and Inspecting Part Details

- **Multi-token Search**: Type any combination of words (e.g., `esp32 bluetooth spi` or `10k 0805`) into the Hub filter box. BenchBear matches across SKU, Name, Spec, **full scraped Description**, MPN, Supplier SKU, Category, Location, Notes, and Project tags. Click **Clear** to reset filters at any time.
- **Persistent Sorting & State**: Sort by **Date Added (Newest)**, **Date Modified (Newest)**, **SKU (A->Z)**, **Name (A->Z)**, **Quantity (Low->High)**, **Quantity (High->Low)**, or **Value (High->Low)**. Your active tab, search query, dropdown filters, and sort selection persist across row edits, deletes, and MkDocs reloads.
- **Clickable Part Detail Modal**: Click any part row or SKU in either the Inventory Hub or the Wiki category Markdown tables to view:
  - Large **Part Photo** and **Pinout / Wiring Diagram** (click either image to open the full-screen zoom lightbox).
  - Complete **Description**, **Specs**, **Bin Location**, **Unit Cost & Extended Value**, **Added / Modified dates**, **Supplier / MPN**, direct **Product Page / Datasheet** buttons, and the last **Stock Movements**.
  - Instant `-1 Stock`, `+1 Stock`, `Print Label`, and `Edit Part` action buttons.

### 4. Locations, Bins, Suppliers, Valuation, and Reorders

- **Locations & Bins tab**: Create bins with Area, Rack, Drawer, and Description (`BIN:BIN-A1`). View live SKU count, total unit count, and dollar value stored inside each bin, click a bin to filter parts inside it, print single bin labels (which include a mini contents list!), or check multiple bins to export one **batch PDF**.
- **Suppliers & Costs tab**: Inspect total inventory valuation rolled up by **Category**, **Location**, and **Supplier**, manage vendor URLs/lead times/shipping notes, and check the **Reorder List** (every part below `Min Stock`, grouped by supplier with suggested order quantities and estimated cost).

### 5. Project BOMs and Atomic Build Deduction

Add a `## BOM` section to any Markdown file in `projects/` using backticked SKUs:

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

Or create/edit BOMs directly inside the **Project BOMs** tab:
- See required vs. in-stock quantities, bin locations, line costs, shortages, and `READY` / `SHORTAGE` status.
- Click **Print BOM Labels** to generate a multi-page PDF for every part in the build.
- Click **Deduct Build** for an **atomic transaction**: either every part is available and all quantities decrement together with project attribution in `audit.jsonl`, or nothing changes and shortages are reported.

### 6. Label Studio, Custom Sizes (mm/in), and Driverless Phomemo Printing

Open the **Label Studio** tab (or click **Print Label** on any part or bin) to preview 1:1 Code 128 + QR labels and print or export.

#### Built-in Presets & Custom Sizes

| Preset ID | Physical Size | Common Use |
|---|---|---|
| `2x1` | `2.00" x 1.00"` (`50.8 x 25.4 mm`) | Standard 2"x1" thermal part/drawer label (default) |
| `2.25x1.25` | `2.25" x 1.25"` (`57.15 x 31.75 mm`) | Larger thermal part label with extra spec space |
| `ql62x29` | `62 x 29 mm` | Brother QL DK-1209 |
| `ql62x42` | `62 x 42 mm` | Brother QL bin label with contents list |
| `m110_40x30` | `40 x 30 mm` (`1.57" x 1.18"`) | Phomemo M110 / M120 / M220 starter roll |
| `m110_50x30` | `50 x 30 mm` (`1.97" x 1.18"`) | Phomemo M110 / M200 wide barcode label |
| `m110_40x20` | `40 x 20 mm` (`1.57" x 0.79"`) | Phomemo M110 drawer/organizer label |
| `m110_30x20` | `30 x 20 mm` (`1.18" x 0.79"`) | Phomemo M110 compact SMD bag label |
| `m110_50x80` | `50 x 80 mm` (`1.97" x 3.15"`) | Phomemo M110 / M200 tall bin & box label |
| **Custom (`mm` / `in`)** | Any `15.0 - 150.0 mm` width/height | Enter custom Width & Height in Label Studio (`mm` or `in` toggle) |

Choose Barcode Style: `combo` (QR + Code 128), `code128` (1D only), or `qr` (2D only).
Export as **Vector PDF** (100% / Actual size, margins: None), **1:1 SVG**, **203-DPI PNG**, **Print HTML**, or **`.phomemo` ESC/POS payload**.

#### Direct Driverless Phomemo M110 / M120 / M200 / M220 Setup

BenchBear renders a crisp **203-DPI monochrome bitmap** with its built-in ESC/POS (`GS v 0`) driver and streams it directly to Phomemo printers without proprietary apps or CUPS drivers:

- **Linux (USB):** Plug in your Phomemo printer over USB -> it usually appears as `/dev/usb/lp0` (or `/dev/ttyACM0`). Click **Refresh Devices** in Label Studio. If `writable: false` (Permission Denied), run `sudo usermod -aG lp $USER` (and `dialout` for `ttyACM*`) and log back in.
- **Linux (Bluetooth SPP):** Pair the printer (`M110` etc.) and bind an RFCOMM serial device:
  ```bash
  sudo rfcomm bind 0 AA:BB:CC:DD:EE:FF 1
  # Appears in BenchBear as /dev/rfcomm0
  ```
- **macOS (Bluetooth SPP / USB):** Pair the Phomemo printer in **System Settings -> Bluetooth**. It appears in Label Studio's device picker as `/dev/cu.M110-...` (or `/dev/cu.*`).
- **Windows (Bluetooth SPP):** Pair the Phomemo printer in **Windows Settings -> Bluetooth & devices**, then open **More Bluetooth settings -> COM Ports** tab to see its **Outgoing** COM port (for example `COM4` or `COM5`). Select or type `COM4` in Label Studio and click **Print to Phomemo**.

### 7. Scanning Barcodes and Supplier Bags

Use the persistent **Scanner Bar** at the top of the Inventory Hub:

1. **USB / Bluetooth Hardware Scanner (Keyboard Wedge):** Leave the scanner box focused and pull the trigger.
2. **Webcam Scan:** Click **`Camera Scan`** (`benchbear.localhost` enables `getUserMedia` in Chromium, Edge, and Firefox; browsers without native `BarcodeDetector` automatically stream frames locally to BenchBear's decoder).
3. **Photo / File Upload:** Click **`Scan Image`** and pick any picture of a label or distributor bag.
4. **Command Line:** `benchbear scan photo-of-label.png`

**Scanner Modes:**
- **Lookup / Jump** -> Filters directly to the part or bin.
- **Check-In (+1)** -> Adds `+1` (or automatically adds the exact bag quantity decoded from **DigiKey / Mouser ANSI MH10.8.2** or **LCSC** 2D barcodes!).
- **Check-Out (-1)** -> Deducts `1` unit from stock.
- **Move to Bin** -> Moves the scanned part to the chosen bin dropdown.
- **Inspect Bin** -> Opens a bin's full part list and value.

### 8. Checking for Updates

- **From the UI:** Click **`Updates`** in the Explorer toolbar or **`Updates (v1.1.0)`** in the Inventory Hub header to check GitHub Releases for newer versions (`GET /api/updates/check`).
- **From CLI / Scripts:**
  ```bash
  benchbear check-update        # or ./wiki.sh check-update
  ./wiki.sh update              # pulls clean git checkout, rebuilds Rust binary, re-syncs & restarts
  ```

---

## Data Storage and Syncing Between Machines

All user state lives cleanly in `data/`:

| Path | Contents |
|---|---|
| `data/inventory.db` | SQLite database (single source of truth) |
| `data/images/` | Local downloaded/uploaded Part Photos and Pinout Diagrams |
| `data/snapshot.json` | Full atomic JSON export, rewritten on every change |
| `data/audit.jsonl` | Append-only log of all stock movements |
| `data/labels/` | Batch/MCP-generated label files |

BenchBear also regenerates human-readable Markdown tables in `inventory/` and `docs/inventory/` (`locations.md`, `suppliers.md`, `valuation.md`, plus one page per part category).

**Nextcloud / Syncthing / Cloud Sync:**
SQLite runs in `DELETE` journal mode with `FULL` synchronous writes, meaning zero lingering `-wal`/`-shm` sidecar files — `inventory.db` is a single self-contained file at rest. **Rule:** run the BenchBear server on one computer at a time and allow file sync to complete before starting on another machine.

**Backup & Recovery:**

```bash
benchbear export                             # force snapshot.json + Markdown refresh
benchbear import-snapshot data/snapshot.json # safely upsert snapshot into a fresh DB
```

`data/`, `mkdocs.yml`, and personal `docs/*.md` / `projects/*.md` pages are listed in `.gitignore` so private bench notes never accidentally leak into Git.

---

## Configuration

BenchBear loads the first config file it finds:

1. Path in `WIKI_CONFIG`
2. `~/.config/benchbear/wiki.toml`
3. `./wiki.toml` (inside the BenchBear folder)
4. `~/.config/projects-parts-wiki/wiki.toml`
5. `~/.config/kodiak/wiki.toml` (for Kodiak compatibility)

Copy [`config.example.toml`](config.example.toml) to `~/.config/benchbear/wiki.toml`:

```toml
site_name = "BenchBear"
projects_dir = "~/Projects"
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

[categories]
"Hardware & Electronics" = ["hardware", "pcb", "circuit", "kicad", "schematic", "sensor", "display", "eink", "oled"]
"Embedded & Firmware" = ["esp32", "rp2040", "pico", "arduino", "firmware", "iot", "wifi", "ble"]
"Software & Tools" = ["software", "cli", "app", "python", "rust", "desktop", "web", "tool", "server"]
"Robotics & Mechanical" = ["robot", "mechanical", "motor", "cad", "3d", "stl", "engine"]
"Audio & Media" = ["audio", "midi", "synth", "sampler", "sound", "dsp"]
"General & Prototypes" = []
```

### Environment Variables

| Variable | Overrides |
|---|---|
| `WIKI_CONFIG` | Config file path |
| `WIKI_ROOT` | BenchBear root folder |
| `WIKI_DATA_DIR` | `data_dir` |
| `BENCHBEAR_HOME` | System-installed Linux user workspace directory (`~/.local/share/benchbear/workspace`) |
| `PROJECTS_DIR` | `projects_dir` |
| `WIKI_SITE_NAME` | `site_name` |
| `WIKI_DOMAIN` | `site_domain` (defaults to `benchbear.localhost`; custom names like `bench.bear` require `./wiki.sh setup`) |
| `WIKI_PORT_WEB` / `WIKI_PORT_API` / `WIKI_PORT_INVENTORY` | Service ports |
| `WIKI_CURRENCY` | `default_currency` |
| `WIKI_LABEL_PRESET` | `default_label_preset` |
| `OLLAMA_URL` / `OLLAMA_MODEL` | Optional local Ollama endpoint and model |

---

## Command Reference

### Service Scripts (`wiki.sh`, `benchbear-wiki`, `benchbear.bat`)

- **Linux / macOS (portable/source):** `./wiki.sh <command>`
- **Linux (`.deb` / `.rpm` / Arch package):** `benchbear-wiki <command>`
- **Windows:** `benchbear.bat <command>` (or `.\benchbear.ps1 <command>`)

| Command | Description |
|---|---|
| `start` | Sync catalog & Markdown tables and launch Wiki (`:8000`), Sync API (`:8765`), and Inventory Hub (`:8090`) |
| `stop` | Stop all BenchBear background services |
| `restart` | Restart all services cleanly (supports systemd user service if enabled) |
| `status` | Show running service status (`wiki.sh` / `benchbear-wiki`) |
| `logs` | Tail service logs (`wiki.sh` / `benchbear-wiki`) |
| `daemon` | Run all services in the foreground (`wiki.sh` / `benchbear-wiki`) |
| `setup` | Install Python venv dependencies, optional custom `hosts`/port-80 setup, and `wiki` shell link |
| `sync` | Regenerate inventory Markdown tables and rebuild the Explorer catalog |
| `build [--project NAME \| --all]` | Generate AI project documentation pages via local Ollama |
| `build-rust` | Compile `benchbear` (`cargo build --release`) |
| `labels <args>` | Pass arguments through to `benchbear label` |
| `check-update` | Check GitHub Releases for a newer version |
| `update` | Pull updates (source checkout), rebuild binary, sync, and restart |

### `benchbear` Rust CLI

Global flags: `--wiki-root <PATH>` and `--data-dir <PATH>`.

| Command | Description |
|---|---|
| `benchbear serve [--host 127.0.0.1] [--port 8090]` | Run standalone Inventory Hub UI + REST API |
| `benchbear mcp` | Run JSON-RPC 2.0 MCP server on stdin/stdout |
| `benchbear export [--format all\|snapshot\|markdown]` | Write `snapshot.json` and/or Markdown inventory tables |
| `benchbear import-snapshot <FILE>` | Merge/restore from a snapshot JSON file |
| `benchbear migrate-md` | Import new SKUs and BOMs from `inventory/*.md` and `projects/*.md` |
| `benchbear label --kind part\|bin --id <ID> [--barcode combo\|code128\|qr] [--preset <ID\|custom:WxH\|custom_in:WxH>] [--format svg\|pdf] --out <FILE>` | Render a 1:1 thermal label file |
| `benchbear scan <IMAGE>` | Decode 1D/2D barcodes from an image and resolve matching part or bin |
| `benchbear fetch-url <URL>` | Test scraping metadata, images, and pricing from a product URL |
| `benchbear check-update [--json]` | Check GitHub Releases against current version |
| `benchbear --version` | Print installed binary version |

---

## REST API

Base URL: `http://127.0.0.1:8090` (JSON responses unless noted; CORS enabled for local tools).

| Method | Path | Description |
|---|---|---|
| GET | `/api/health` | Service status, DB path, record counts, `zbar_available` flag |
| GET | `/api/updates/check` | Check GitHub Releases for newer version metadata |
| GET / POST | `/api/parts` | List/search parts (`?q=&category=&location=&supplier=&low_stock=1&sort=...`) or create/upsert |
| POST | `/api/parts/fetch-url` | Scrape product URL (`{"url": "..."}`) or parse pasted browser Page Source (`{"url": "...", "html": "..."}`, 8 MiB limit) |
| GET / PUT / DELETE | `/api/parts/{sku}` | Fetch detail (with supplier quotes & 50 movements), update, or delete part |
| POST | `/api/parts/{sku}/image` | Upload or persist part photo / pinout diagram locally to `data/images/` |
| GET | `/api/images/{filename}` | Serve locally stored part photos and pinout diagrams |
| POST | `/api/parts/{sku}/adjust` | Adjust stock (`delta`, `reason`, `note`, `unit_cost`, `supplier_id`, `project_slug`) |
| POST | `/api/parts/{sku}/move` | Move part to another bin (`location_code`, `note`) |
| POST / DELETE | `/api/parts/{sku}/suppliers[/{id}]` | Add, update, or remove alternate supplier quotes |
| GET / POST / PUT / DELETE | `/api/locations[/{code}]` | Manage storage locations/bins; `/api/locations/{code}/parts` lists contents |
| GET / POST / PUT / DELETE | `/api/suppliers[/{id}]` | Manage suppliers |
| GET / POST | `/api/boms` & `/api/boms/{slug}/deduct` | List, create/update, and atomically deduct project BOMs |
| GET | `/api/valuation` & `/api/reorder` | Valuation breakdowns and grouped low-stock reorder lists |
| GET | `/api/movements` | Recent stock audit movements (`?limit=100`) |
| GET | `/api/labels/presets` | List built-in label presets & dimensions |
| GET | `/api/labels/part/{sku}.{svg\|pdf\|html\|png\|phomemo}` | Render part label (`?barcode=&preset=&w_mm=&h_mm=&w_in=&h_in=`) |
| GET | `/api/labels/bin/{code}.{svg\|pdf\|html\|png\|phomemo}` | Render bin label with contents list |
| POST | `/api/labels/batch.pdf` | Generate multi-page PDF batch of part/bin labels |
| GET | `/api/printers/phomemo/devices` | Discover writable Phomemo USB/Bluetooth serial ports |
| POST | `/api/printers/phomemo/print` | Send ESC/POS rasterized label straight to `/dev/usb/lp*`, `/dev/rfcomm*`, `/dev/cu.*`, or `COM*` |
| POST / GET | `/api/barcodes/decode` & `/api/barcodes/resolve?code=...` | Decode barcode images or resolve scanned payloads |
| POST | `/api/export` | Force rewrite of `snapshot.json` and Markdown tables |
| GET | `/api/export/download?format=md\|csv\|json` | Download single-file Markdown sheet, RFC 4180 CSV, or JSON snapshot (`?q=&category=&location=&supplier=&low_stock=&inline=1`) |

---

## MCP Server (AI Assistants)

`benchbear mcp` exposes 18 tools over Model Context Protocol stdio so local or cloud AI assistants (Antigravity, Claude Desktop, Kodiak, etc.) can read BOMs, check stock before suggesting hardware designs, log builds, and generate labels (example in [`configs/mcp_config.json`](configs/mcp_config.json)):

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
|---|---|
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

---

## Kodiak Integration

BenchBear originated as Kodiak's `ProjectsWiki` and remains 100% compatible with it (`~/.config/kodiak/wiki.toml`, shared ports, shared project page pipeline, and local Ollama docs generation shown below).

![Kodiak project summary rendered inside BenchBear](docs/screenshots/kodiak-summary.png)

To backport BenchBear features into a Kodiak checkout (`Kodiak/BenchBear/`):

```bash
./scripts/sync_to_kodiak.sh --dry-run /path/to/Kodiak/BenchBear   # preview changes
./scripts/sync_to_kodiak.sh /path/to/Kodiak/BenchBear
cd /path/to/Kodiak/BenchBear && cargo build --release && ./wiki.sh sync
```

See [MIGRATION.md](MIGRATION.md) for details.

---

## Repository Layout

```text
BenchBear/
├── Cargo.toml / Cargo.lock        Rust crate (binary: benchbear, bundled SQLite)
├── src/
│   ├── main.rs                    CLI entrypoint
│   ├── config.rs                  Config file / env / CLI resolution
│   ├── db.rs                      SQLite schema, costing, full-text search, BOMs, resolution
│   ├── scrape.rs                  URL scraper, pinout detector, local image cache, pack price parser
│   ├── update.rs                  GitHub release update checker
│   ├── export.rs                  snapshot.json + Markdown table generator
│   ├── web.rs                     Axum REST API & static UI server
│   ├── ui.rs, ui_page.html        Self-contained Inventory Hub & Label Studio web app
│   ├── mcp.rs                     18-tool stdio MCP server
│   └── barcodes/
│       ├── code128.rs             Code 128 encoder
│       ├── qr.rs                  QR encoder
│       ├── labels.rs              Presets, custom mm/in dimensions, SVG & HTML layouts
│       ├── pdf.rs                 Vector PDF writer
│       ├── phomemo.rs             203-DPI PNG & ESC/POS Phomemo M110-M220 direct printer driver
│       └── decode.rs              zbarimg + native Rust QR decoding + bag parser
├── packaging/                     Arch PKGBUILD, .deb/.rpm builder, desktop entry, bootstrapper
├── .github/workflows/release.yml  Cross-platform CI build (Windows x64, macOS arm64, Arch, Deb, RPM)
├── wiki.sh                        Linux/macOS service manager
├── benchbear.bat / benchbear.ps1  Windows launchers
├── wiki_server.py                 Cross-platform service runner
├── make_wiki.py / build_wiki.py   Project catalog & optional Ollama page builder
├── sync_api.py                    Sync & Smart Tune local API
├── docs/                          Wiki source, Explorer JS/CSS, screenshots
├── inventory/                     Generated Markdown part & valuation tables
├── projects/                      Project pages & BOM examples
├── mcp/                           Python MCP shim & docs
└── scripts/sync_to_kodiak.sh      Kodiak backport helper
```

---

## Development

```bash
cargo test
cargo build --release
./target/release/benchbear --wiki-root . serve --port 18090
```

Test thermal label scanning end-to-end:

```bash
./target/release/benchbear label --kind part --id MCU-001 --barcode combo --preset m110_40x30 --format pdf --out /tmp/label.pdf
gs -q -dNOPAUSE -dBATCH -sDEVICE=png16m -r300 -sOutputFile=/tmp/label.png /tmp/label.pdf
zbarimg /tmp/label.png
```

Contributions are welcome. Please keep emojis out of source code, scripts, and docs, and ensure `cargo test` passes before opening a pull request.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `Address already in use` | Ports 8000, 8765, or 8090 are occupied. Run `./wiki.sh stop` / `benchbear.bat stop`, or change ports in `wiki.toml`. |
| Windows SmartScreen / macOS Gatekeeper blocks launch | On Windows: **More info -> Run anyway**. On macOS: `xattr -dr com.apple.quarantine .` inside the extracted folder. |
| Inventory tab in Wiki is blank | Check that the Rust backend (`:8090`) is running (`./wiki.sh status` or `http://benchbear.localhost:8090`). |
| `MkDocs was not found` | Run `./wiki.sh setup` or remove and regenerate the venv, or `pip install mkdocs-material pyyaml`. |
| Phomemo printer shows Permission Denied on Linux | Run `sudo usermod -aG lp $USER` (for `/dev/usb/lp*`), log out and back in, then click **Refresh Devices** in Label Studio. |
| Phomemo Bluetooth port not found | Linux: bind RFCOMM (`sudo rfcomm bind 0 <MAC> 1` -> `/dev/rfcomm0`). macOS: pair in System Settings -> `/dev/cu.*`. Windows: pair in Bluetooth settings -> check Outgoing COM port (`COM3`, `COM4`, etc.). |
| Camera Scan button does nothing | Browsers restrict cameras to secure contexts: open `http://benchbear.localhost:8000` (not a LAN IP). |
| Images decode QR but not Code 128 | Install `zbar` (`zbar-tools` on Ubuntu/Debian, `zbar` on Arch/Fedora/macOS) and confirm `"zbar_available": true` on `/api/health`. |
| Store URL fetch returns bot check / empty metadata | Open the product URL in your browser, press `Ctrl+U` -> `Ctrl+A` -> `Ctrl+C`, and paste into the **Paste HTML** box that opens in the modal. |
| Manual edits to `inventory/*.md` are overwritten | After initial import, `data/inventory.db` is the source of truth. Edit parts via UI/API/MCP, or run `benchbear migrate-md` for new SKUs. |

---

## Roadmap

- Direct CUPS driver integration for Brother QL / Zebra network printers
- Multi-label Avery-style sheet layouts (Letter / A4 PDFs)
- Optional live supplier API lookups (DigiKey, Mouser, LCSC stock & pricing)
- Multi-location split stock quantities per part

---

## License

BenchBear is free software released under the **GNU General Public License v3.0** (`GPL-3.0-only`). You may use, study, share, and modify it; any distributed derivative work must also be licensed under GPLv3 with source available. See [LICENSE](LICENSE).

Copyright (c) 2026 Aureus K'Tharr.

<p align="center">
  <img src="docs/Bear-built-logo.png" alt="Bear Built" width="140" />
</p>
