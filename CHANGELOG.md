# Changelog

All notable changes to BenchBear are documented here. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses [Semantic Versioning](https://semver.org/).

## [1.9.0] - 2026-12-15

### Added

- **3D Printing Bench Tab (`3d_printing.md`, `src/db.rs`, `src/models.rs`, `src/printing.rs`, `src/web.rs`, `src/ui_page.html`)**:
  - Track filament spools (remaining grams, refill/use logging, color swatches, links, and low-stock indicators), printer profiles (kinematics, firmware, nozzle diameter, and build volume), and print jobs linked to part SKUs with automatic one-time filament stock deduction on completion.
  - Added optional two-way sync and conflict resolution with SliceBear (`Sync from SliceBear`, `Push to SliceBear`, and kept-delete tombstones so records deleted in BenchBear stay deleted until modified upstream).
- **Per-Machine Spool Calibration Storage & Editor (`src/models.rs`, `src/db.rs`, `src/printing.rs`, `src/ui_page.html`)**:
  - Stores optional spool-wide default tuning alongside `[spools.machines.<machine_id>]` per-printer tuning (`nozzle_temp_c`, `bed_temp_c`, `flow_ratio`, `max_volumetric_flow_mm3_s`, `pressure_advance`, `retract_mm`, `wipe_mm`) in SQLite (`calibration_json` column with automatic schema migration).
  - Preserves unknown TOML keys and merges per-printer calibration maps cleanly both ways with SliceBear `filament.toml`, shows per-printer tuning badges in the Spools table, and provides a collapsible **Per-printer filament tuning** editor inside the spool form.

### Changed

- **Unified v1.8.0 & SliceBear Features (`src/web.rs`, `src/ui_page.html`)**:
  - Merged `v1.8.0` release work (browser capture routes, queue caps, Amazon parsing fixes, project media pages, and extension packaging) together with the 3D Printing Bench tab.

### Fixed

- **Dev-Sync Target Cache (`scripts/dev_sync.sh`)**:
  - Redirects `dev-sync` debug builds outside `target/` via `BENCHBEAR_DEV_TARGET_DIR` (linking `target/debug/benchbear` back) and hashes filenames NUL-separated so paths with spaces no longer break rebuild detection.

## [1.8.0] - 2026-12-08

### Added

- **Project Media Pages (`inspect_projects.py`, `rebuild_accurate_docs.py`, `sync_api.py`, `wiki.sh`)**:
  - Automatic Sync now scans project folders, rebuilds pages from the inventory, and refreshes the catalog in one flow. Project pages show manuals, CAD files, notes, videos, photo galleries, and file actions instead of bare file listings.
- **In-Page File Viewer (`docs/extra.js`, `docs/extra.css`)**:
  - Project photos, PDFs, and text files open in an in-page viewer, with a full-size photo view and a direct download fallback.
- **Project PDF Images (`wiki_pdf.py`, `sync_api.py`)**:
  - Project PDF exports now embed local project images through a safe image resolver. Source and exported documents can use project-relative or `/files/` image paths.
- **Visible Sync Warnings (`sync_api.py`, `docs/extra.js`, `docs/extra.css`)**:
  - Sync warnings appear in the Explorer status line when a project scan or page rebuild fails. The catalog still refreshes, and the warning clears after a clean Sync.

### Changed

- **Automatic Sync Recovery (`wiki.sh`, `sync_api.py`)**:
  - The sync flow keeps the three-step order: scan projects, rebuild pages, then refresh the catalog. Scan and page rebuild failures no longer stop the service or the catalog refresh.
- **Kodiak Sync (`scripts/sync_to_kodiak.sh`)**:
  - Kodiak now receives `wiki_config.py` with its workspace and data paths preserved during a sync.

### Fixed

- **Empty Project Pages (`rebuild_accurate_docs.py`, `sync_api.py`)**:
  - Project pages that previously showed only a file list now include their available media and document links.
- **Sync Status Overwrite (`docs/extra.js`)**:
  - The refreshed grid no longer replaces the Sync result or warning text with the default project count.
- **PDF Export Images (`wiki_pdf.py`, `sync_api.py`)**:
  - PDF exports now resolve project images instead of leaving image placeholders.

## [1.7.0] - 2026-12-08

### Added

- **Browser Capture Integration Tests (`src/web.rs`, `Cargo.toml`, `Cargo.lock`)**:
  - Added route-level tests for JSON and multipart `POST /api/capture`, one-shot `GET /api/capture/:id` consumption, and unknown or expired capture IDs.
  - Extracted the Axum route table into `app_router` so tests run against the real router, and added `tower` as a dev-dependency to dispatch test requests.

### Changed

- **Browser Capture Queue Limits (`src/web.rs`)**:
  - Limited pending captures to 8 drafts, 512 KiB per parsed draft, and 2 MiB total. The oldest draft is evicted first when either limit is reached.
  - Shortened capture lifetime from 30 minutes to 5 minutes and added a 30-second sweeper for expired drafts.
  - Oversized drafts now return HTTP 413 for JSON clients or redirect forms with a `capture_error` message.

### Fixed

- **Unbounded Capture Memory (`src/web.rs`)**: Repeated browser captures can no longer grow the pending queue without limit or hold stale drafts for 30 minutes.

## [1.6.0] - 2026-12-08

### Added

- **Browser Capture & Bookmarklet (`src/web.rs`, `src/ui_page.html`, `src/scrape.rs`)**:
  - Added `POST /api/capture` for product pages the user already has open in their browser. It accepts `multipart/form-data` or urlencoded posts from the new **Send to BenchBear** bookmarklet and JSON from the Chrome/Firefox extension, parses the submitted HTML, and parks the draft for 30 minutes. Forms redirect to `/?capture=<id>`; JSON gets `{ id, open_url }`. `GET /api/capture/:id` consumes the draft, and requests are capped at 24 MB.
  - The Add Part dialog now offers a draggable **Send to BenchBear** bookmarklet and listens for `benchbear-capture` messages from the extension, loading the capture into the open dialog instead of opening a second BenchBear tab.
- **Amazon Product Parsing (`src/scrape.rs`)**:
  - Recognizes ASINs from `/dp`, `/dp/product`, `/gp/product`, `/gp/aw/d`, `/exec/obidos/ASIN`, `/o/ASIN`, `/gp/offer-listing`, and `?asin=` URLs, plus the `amzn.to`, `amzn.eu`, and `amzn.asia` short domains.
  - Reads Amazon's buy-box price from the core price containers and embedded `twister-plus-price-data-price` / `priceAmount` data, skipping sponsored and strike-through list prices, and recovers the ASIN from the hidden `ASIN` input when the URL has none.
  - Raised the page-size cap to 12 MB so live Amazon DOMs captured from the browser parse instead of failing.
- **Signed Extension Release Assets (`extras/browser-extension/`, `packaging/build-browser-extension.sh`, `.github/workflows/release.yml`)**:
  - App releases now attach the Mozilla-signed Firefox XPI and the Chrome ZIP alongside the app packages. Extension 1.2.0 is already signed on AMO, so the release reuses its signed build instead of resubmitting it.

### Changed

- **Anti-Bot Guidance (`src/scrape.rs`)**: The CAPTCHA/anti-bot message now points to the **Send to BenchBear** bookmarklet or browser extension before suggesting a manual page-source paste.

### Fixed

- **Amazon Short and Mobile URLs (`src/scrape.rs`)**: ASINs are no longer dropped for mobile, offer-listing, legacy `/exec/obidos`, and `?asin=` links.
- **Amazon Price Selection (`src/scrape.rs`)**: Prices are taken from the buy box rather than the first offscreen price, which could be a sponsored item, coupon, or list price.
- **Duplicate Suggestions (`src/ui_page.html`)**: Host-platform tokens such as `ESP32`, `STM32`, `Mega2560`, and `Raspberry Pi` no longer count as the part's own model when matching "same model" duplicates.

## [1.5.1] - 2026-12-07

### Changed

- **Aureustaur GitHub Migration**: Updated repository URLs, updater endpoint (`Aureustaur/BenchBear`), packaging metadata, and release scripts for the `Aureustaur` GitHub account.

## [1.5.0] - 2026-12-06

### Added

- **Multiple Wiki Project Folders (`wiki_config.py`, `make_wiki.py`, `sync_api.py`, `build_wiki.py`, `inspect_projects.py`, `rebuild_accurate_docs.py`, `config.example.toml`)**:
  - Added `projects_dirs = [...]` (plus a `PROJECTS_DIRS` environment override) so BenchBear indexes projects from any number of folders, with `realpath` de-duplication and automatic disambiguation of identically named projects across roots. The legacy single `projects_dir` key keeps working.
  - Added `GET /folders`, `GET /folders/suggest`, `GET /folders/list`, and `POST /folders` (`add` / `remove`, with automatic catalog rescan) to the Sync API, plus multi-root file serving with traversal protection.
- **Settings: Wiki Project Folders Manager (`docs/settings.md`, `docs/extra.js`, `docs/extra.css`)**:
  - Added a **Wiki Project Folders** card listing each folder with its project count, a clearly labeled red **Remove** button on every row, path autocomplete, and a **Browse...** button that opens a cross-platform in-browser folder picker (Home, drive and mount shortcuts, **Up**, **Show hidden**, **Use Path**, and **Add This Folder**). The picker works the same on Linux, macOS, Windows, headless `systemd` services, and Kodiak.
  - Explorer cards show a small source-folder badge when more than one folder is configured.
- **Project Article PDF Export & Print (`wiki_pdf.py`, `sync_api.py`, `docs/extra.js`, `docs/extra.css`)**:
  - Added `wiki_pdf.py`, a zero-dependency pure-Python PDF renderer, and `GET /export-pdf?slug=...` with `realpath` containment.
  - Added **Export PDF** and **Print** buttons under the title of every project summary page, **Export PDF** in Quick Peek, and a clean `@media print` layout.
- **Database & Storage Sizes in Stats (`src/web.rs`, `docs/settings.md`, `docs/extra.js`)**:
  - Extended `/api/health` with a `storage` block (database size including `-wal` / `-shm`, part media size and count, snapshot, audit log, total data directory, and wiki docs size) and added **Database Size** and **Part Media** tiles plus **Storage Breakdown** and **Wiki Docs Size** rows to Settings.
- **41-Category Parts Taxonomy (`src/db.rs`, `src/scrape.rs`, `src/export.rs`, `src/web.rs`, `src/main.rs`, `src/ui_page.html`, `docs/extra.js`, `make_wiki.py`)**:
  - Replaced the 5 default categories with 41 canonical categories (including `MCU`, `Sensors`, `Displays`, `BMS`, `Motor Drivers`, `Relays & SSRs`, `RF & Wireless`, `3D Printer Parts`, and `Completed Projects`), each with a unique 3-letter SKU prefix and a readable display name.
  - Added an `app_meta` table and a one-time automatic category rescan on upgrade that reclassifies legacy parts while preserving manual and custom categories, and generated a wiki inventory page for every category, sorted alphabetically in the sidebar.
- **Quick Thermal Print Dialog & Label Styles (`src/barcodes/labels.rs`, `src/mcp.rs`, `src/ui_page.html`)**:
  - Added **Print Label** and **Print Barcode** buttons on every inventory row and in Part Details, opening a compact `#quickPrintDialog` with live SVG preview, style switcher (`Part Label`, `Barcode`, `QR`, `Combo`), Phomemo M110 roll presets (default `m110_40x30`), direct Phomemo print, system print, and **Open in Label Studio**.
  - Added `TextOnly` and `BarcodeOnly` label styles and fixed Code 128 caption centering.
- **Pinout View / Part View Toggle (`src/ui_page.html`, `docs/extra.js`)**:
  - Added a toggle button to image lightboxes when a part has both a photo and a pinout diagram.

### Changed

- **Inventory Table Layout (`src/ui_page.html`)**:
  - Moved the part photo (or a `No Photo` placeholder) to a `76x76px` far-left **Item** column with the SKU and category stacked below, and stacked row actions into two rows (`Pinout`, `Edit`, delete on top; `Print Label`, `Print Barcode` below).
- **Status Colors (`src/ui_page.html`, `docs/extra.css`)**:
  - The delete button is always red, all low-stock indicators use amber instead of red, and the **Clear** filter button is highlighted in amber while a category filter is active.
- **Single-Row Header & Compact Settings Layout (`docs/extra.css`, `docs/extra.js`, `docs/settings.md`, `mkdocs.example.yml`)**:
  - Moved the Project Explorer, Inventory & Parts, and Settings buttons into the main header row between the BenchBear title and Search, and collapsed the top-level navigation to those three entries.
  - Stacked **Scans, Sync & Maintenance** under a compact **Startup & Updates** card in Settings.
- **Live Folder Configuration (`wiki.sh`, `wiki_config.py`)**:
  - `wiki.sh` no longer exports `PROJECTS_DIR`, so folder changes made in Settings take effect without a restart.
- **Code Quality (`src/`)**:
  - Applied `cargo fmt` across the crate and resolved all `cargo clippy -D warnings` findings.

### Fixed

- **Hidden `.versions` Page 404 (`make_wiki.py`)**:
  - Dotfiles in `docs/` are no longer indexed as project pages.
- **Release Packages Missing PDF Renderer (`.github/workflows/release.yml`, `packaging/`)**:
  - Added `wiki_pdf.py` to the Linux, macOS, Windows, and Arch release packages.

## [1.4.0] - 2026-12-06

### Added

- **BenchBear Custom Logo & App Icon (`assets/benchbear-logo.svg`, `assets/benchbear-icon.svg`, `docs/benchbear-icon.png`)**:
  - Added the geometric PCB emerald-and-gold BenchBear horizontal banner lockup (`2000 x 800`) and transparent-corner rounded-square app icon (`1024 x 1024` and `512 x 512`), plus dual-theme Bear Built footer logos (`assets/bear-built-logo-dark.png`, `assets/bear-built-logo-light.png`).
- **Dedicated Settings Page & Gear-Icon Tab (`docs/settings.md`, `docs/extra.css`, `docs/extra.js`)**:
  - Added a right-aligned gear-icon `Settings` tab under the top-right Search bar and wired `docs/settings.md` into MkDocs navigation, workspace sync, `.gitignore`, and all platform release packages.
  - Shows live workbench stats (`Projects`, `Categories`, `Inventory SKUs`, `Total Units`, `Inventory Value`, `Low Stock`, `Storage Bins`, `Project BOMs`), `:8090` / `:8765` service health, `zbar` availability, SQLite/data paths, `benchbear.service` Start-at-Boot toggle, on-demand GitHub update checks, project re-scan, Markdown/snapshot sync, category audit, Ollama missing-doc build, and `.md`/`.csv`/`.json` export downloads.
- **Dark (Default) & Light Color Palette (`docs/extra.css`, `docs/extra.js`, `docs/inventory-hub.md`, `src/ui_page.html`)**:
  - Added a persistent **Dark (Default) / Light** palette toggle in Settings (and a standalone **Light/Dark** toggle in the Inventory Hub topbar) synced across MkDocs (`:8000`) and the embedded Rust Inventory Hub (`:8090`) via `localStorage`, `?theme=`, and `postMessage`.
- **Security Policy & Automated Structured Release Notes (`SECURITY.md`, `.github/scripts/release-notes.sh`)**:
  - Added `SECURITY.md` covering supported versions, private reporting, loopback/CORS boundaries, SSRF/HTML/image limits, and thermal device path checks, and wired `.github/scripts/release-notes.sh` into `.github/workflows/release.yml`.

### Changed

- **Dark Slate & PCB Emerald Banner & Compact Header (`docs/extra.css`, `docs/index.md`, `docs/inventory-hub.md`, `src/ui_page.html`, `src/web.rs`, `make_wiki.py`, `mkdocs.example.yml`)**:
  - Replaced the `"Bear Built"` header icon across MkDocs, the Rust Inventory Hub (`/assets/logo.png`), and Linux/macOS/Windows packages with `docs/benchbear-icon.png`.
  - Switched the default banner and accent palette from burnt orange (`#a42600` / `#e06338`) to Dark Slate (`#1b242d`) and PCB Emerald (`#25c16b` / `#16804a`).
  - Kept all navigation tabs on a single horizontal line, enlarged the top-right Search bar, removed duplicate `BenchBear` page headings and top content spacer padding, and refreshed `README.md`, documentation screenshots (`docs/screenshots/*.png`), and Kodiak sync scripts (`scripts/sync_to_kodiak.sh`, `scripts/dev_sync.sh`).

## [1.3.0] - 2026-12-06

### Added

- **Category, Location/Bin & Primary Supplier Dropdowns with Inline Creation (`src/ui_page.html`, `docs/extra.js`)**:
  - Replaced text/datalist inputs in the Add/Edit Part modal with `<select>` dropdowns for `Category *`, `Location / Bin`, and `Primary Supplier`, each with an inline `+ Add new ...` input row, `Enter` to confirm, `Escape` to cancel without closing the modal, automatic category slug normalization, and auto-commit on **Save Part**.
- **Auto-SKU Generation & Category-to-SKU Sync (`src/web.rs`, `src/ui_page.html`)**:
  - Added `GET /api/parts/next-sku?category=...` (`next_sku_handler`) backed by `Database::next_sku_for_category`.
  - Auto-populates the next available SKU on modal open in Add mode, keeps the SKU prefix synchronized when changing categories, and adds an **Auto** button (`#pfSkuAutoBtn`) plus duplicate-SKU hints (`#pfSkuHint`).
- **Category Audit & Bulk Reclassification (`src/db.rs`, `src/web.rs`, `src/scrape.rs`, `src/ui_page.html`)**:
  - Added `GET /api/parts/audit-categories` (`audit_categories_handler`) and `POST /api/parts/reclassify` (`reclassify_parts_handler`) with transactional `Database::update_part_categories()`.
  - Added `classify_part_category_with_reason()` with word-boundary keyword matching, expanded sensor/module/audio/RF/charger/relay/hardware rules, and compatibility-clause stripping (`"for Arduino"`, `"compatible with ESP32"`) so sensors and modules are not misclassified as `microcontrollers`.
  - Added the **Audit Categories** modal (`#catAuditDialog`) in the Inventory toolbar to review flagged mismatches, inspect classification reasons, override any target category via dropdown, and apply selected updates in one click.
- **Existing-Part Duplicate Detection & Stock Merge (`src/ui_page.html`)**:
  - Added live multi-signal duplicate detection (`findPotentialDuplicateParts`) checking exact SKU, normalized Product URL / Amazon ASIN, Supplier SKU, MPN, and Part Name / IC model tokens (e.g. `BME280`, `ESP32-S3`, `PCM5102`, `RP2040`).
  - Added `#pfDupBanner` with one-click **`+ Add <qty> to Stock`**, **`Edit <SKU>`**, and **`Ignore & Keep as New`** actions plus a save-time confirmation guard in Add mode.
- **Add/Edit Part Modal Workflow Upgrades & Dev Live Reload (`src/ui_page.html`, `src/ui.rs`, `scripts/dev_sync.sh`)**:
  - Added wider 4-column modal fields for Part Name, Spec, and URLs, inline external-link buttons (`↗`), bidirectional `Quantity`/`Unit Cost` and `Final Qty`/`Final Cost` calculator sync, image drag-and-drop + clipboard **Paste**, **Save & Add Another**, and `#pkgList`/`#projList` datalists.
  - Added optional `BENCHBEAR_UI_HTML` disk template reload in `src/ui.rs` and `scripts/dev_sync.sh` for automatic local dev sync with systemd and `Kodiak/BenchBear`.

### Changed

- **Full-Page Compact Layout Revamp (`src/ui_page.html`)**:
  - Streamlined top chrome into a compact `44px` sticky `.topbar` with a clickable **Low** stock filter pill and compact `.embed-strip` for embedded views.
  - Combined the tab strip and barcode scanner into a unified `.app-nav` row, tightened the Inventory filter toolbar onto a single row with a `/` keyboard search shortcut, consolidated the Inventory table into 7 overflow-free columns with inline `−` / `+` stock steppers, made valuation summary rows clickable, and made the Label Studio live preview sticky.

## [1.2.0] - 2026-12-02

### Added

- **Browser-Downloadable Inventory Exports (`src/export.rs`, `src/web.rs`)**:
  - Added `GET /api/export/download` (`download_export_handler`) supporting `format=md|csv|json`, optional active-filter scoping (`?q=&category=&location=&supplier=&low_stock=true`), and `inline=1` text mode.
  - Added `build_combined_markdown()` to generate a single self-contained Markdown sheet (`benchbear-inventory-YYYY-MM-DD.md`) with summary stats, parts grouped by category, specs/packages/bins/suppliers/MPNs/links, part details & notes, storage locations, suppliers, low-stock reorder lists, and project BOMs.
  - Added `build_parts_csv()` with RFC 4180 cell quoting for Excel, Google Sheets, and AI uploads.
  - Added `test_build_parts_csv_escapes_rfc4180` and `test_build_combined_markdown_full_and_filtered` unit coverage (`19` Rust tests total).
- **Export & Download Inventory Modal & Clipboard Copy (`src/ui_page.html`)**:
  - Added `#exportDialog` with one-click browser downloads (`.md`, `.csv`, `.json`), one-click **Copy Markdown** clipboard export (with plain-HTTP/iframe fallback) for pasting directly into Gemini or other AI tools, an optional **Only export currently filtered inventory** toggle, and inline timestamp confirmation for local sync.

### Changed

- **Clarified Export vs. Local Wiki Sync (`src/ui_page.html`)**:
  - Replaced the ambiguous **Sync Markdown** header and embedded-strip button with **Export / Download**, added a **Download Sheet** button to the Inventory tab toolbar, and moved local disk regeneration (`POST /api/export`) into a clearly labeled **Local Wiki & Folder Sync** section inside the export dialog.

## [1.1.0] - 2026-11-28

### Added

- **Browser Page Source Fallback for Bot-Gated Stores (`src/scrape.rs`, `src/web.rs`, `src/ui_page.html`)**:
  - Added `parse_product_html()` and `populate_draft_from_html_response()`, plus optional `html` payload support (with an `8 MiB` request body cap) on `POST /api/parts/fetch-url`.
  - When **Fetch Info** detects a CAPTCHA, `HTTP 202` / AWS WAF challenge, or missing metadata, the Add/Edit Part modal automatically reveals **Paste HTML** (`#pfHtmlPasteBox`) with `Ctrl+U -> Ctrl+A -> Ctrl+C` guidance and parses title, specs, price, pack size, feature bullets, and product/pinout images automatically on paste.
- **No-Full-Refresh Inventory CRUD (`src/export.rs`, `src/web.rs`, `docs/extra.js`)**:
  - Split `export::sync_portable()` from `export::sync_all()` so part, location, supplier, and BOM CRUD operations update `data/snapshot.json` and `inventory/*.md` without rewriting `docs/inventory/*.md` or triggering MkDocs LiveReload page flashes; Wiki `/inventory/` views trigger `/api/export` before reloading.
- **Read-Only Install Workspace Separation (`wiki_config.py`, `wiki_server.py`, `sync_api.py`, `make_wiki.py`, `build_wiki.py`, `inspect_projects.py`, `rebuild_accurate_docs.py`, `wiki.sh`)**:
  - Added `get_workspace_dir()` and `ensure_workspace_ready()` so packaged installs under read-only system paths write generated Wiki/inventory outputs cleanly to `~/.local/share/benchbear/workspace` (`%LOCALAPPDATA%\benchbear\workspace` on Windows) or `$BENCHBEAR_HOME` / `$BENCHBEAR_WORKSPACE`.

### Changed

- **Ultrawide Layout, Wrapping Action Rows & Dark `<select>` Theme (`src/ui_page.html`, `docs/extra.css`)**:
  - Widened `.md-grid` and Hub containers for ultrawide monitors, enabled flex wrapping on `.md-tabs__list`, `.bb-inline-actions`, and `.row-actions`, and styled `<select>` controls with `color-scheme: dark`, SVG chevrons, and readable dark dropdown `<option>` backgrounds in WebKitGTK/Linux browsers.
- **Unit Cost & Scraper Metadata**: Expanded `MAX_HTML_BYTES` to `4 MiB` and added `parses_pasted_browser_html_and_flags_blocked_captcha` unit coverage (`17` Rust tests total).

### Fixed

- **URL Slug False-Positive & Soft-Block Shell Detection (`src/scrape.rs`)**:
  - Detected `HTTP 202`, `awswaf` / `challenge.js`, `<html class="a-no-js">`, bare storefront titles, and `!html_extracted` even when URL slugs pre-fill `name`, returning `fetched = false, blocked = true` with explicit guidance instead of silently succeeding with empty metadata.
- **Inline Modal Validation (`src/ui_page.html`)**:
  - Added `.modal-error` banners inside open `<dialog>` modals, `.field-invalid` highlighting/focus on missing required inputs, `novalidate` handlers, and `Number.isFinite` numeric parsing guards so modal errors are never hidden behind the HTML5 top layer.
- **Systemd `benchbear.service` & Launcher Quoting (`wiki.sh`, `sync_api.py`)**:
  - Split `stop_processes()` from `stop_all()` so `wiki.sh daemon` stops child processes without stopping its own systemd service, resolved `WIKI_DIR` via `readlink -f`, fixed `wiki.sh` config export quoting via `shlex.quote` and `sys.argv[1]`, and skipped `/etc/hosts` prompts for `*.localhost` domains.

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

[1.5.1]: https://github.com/Aureustaur/BenchBear/releases/tag/v1.5.1
[1.5.0]: https://github.com/Aureustaur/BenchBear/releases/tag/v1.5.0
[1.4.0]: https://github.com/Aureustaur/BenchBear/releases/tag/v1.4.0
[1.3.0]: https://github.com/Aureustaur/BenchBear/releases/tag/v1.3.0
[1.2.0]: https://github.com/Aureustaur/BenchBear/releases/tag/v1.2.0
[1.1.0]: https://github.com/Aureustaur/BenchBear/releases/tag/v1.1.0
[1.0.0]: https://github.com/Aureustaur/BenchBear/releases/tag/v1.0.0
[0.2.0]: https://github.com/Aureustaur/BenchBear/commit/96755f1
