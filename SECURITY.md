# Security Policy

## Supported Versions

Only the latest release receives security patches.

| Version | Supported |
| ------- | --------- |
| 1.7.x   | Yes       |
| < 1.7   | No        |

## Reporting a Vulnerability

If you discover a security vulnerability in BenchBear, do not open a public issue.

Report vulnerabilities privately via [GitHub Security Advisories](https://github.com/Aureustaur/BenchBear/security/advisories/new).

### Scope

BenchBear is local-first with no account system, telemetry, or cloud backend. Its highest-risk surfaces are:

- **Local HTTP servers & CORS (`127.0.0.1`)**: `benchbear` (`:8090`), MkDocs (`:8000`), and `sync_api.py` (`:8765`) bind to loopback by default with permissive CORS for local tooling and no authentication. Keep these services bound to loopback and do not expose them directly to untrusted networks.
- **URL scraper & image proxy (`src/scrape.rs`, `/api/parts/fetch-url`, `/api/proxy-image`)**: Fetches operator-supplied public `http://` and `https://` URLs with SSRF validation blocking `localhost`, `.localhost`, `.local`, `.internal`, loopback, link-local, RFC 1918/private, CGNAT, and IPv6 ULA ranges, enforcing a `4 MiB` HTML parse cap, `8 MiB` request body cap, and `10 MiB` image size cap.
- **Thermal printer device writes (`src/barcodes/phomemo.rs`, `/api/printers/phomemo/print`)**: Validates device paths strictly against `/dev/usb/lp*`, `/dev/rfcomm*`, `/dev/ttyACM*`, `/dev/ttyUSB*`, `/dev/cu.*`, `/dev/tty.*`, and Windows `COM1..=COM256`.
- **Local storage, snapshots & exports (`data/`)**: SQLite database (`data/inventory.db`), atomic `snapshot.json` import/export, local image paths under `data/images/`, and generated Markdown/CSV/JSON exports.
- **Project folder management, file serving & PDF export (`sync_api.py`, `wiki_pdf.py`)**: `GET /folders/list` lists directory names (never file contents) so the Settings **Browse...** picker can choose project folders; `POST /folders` writes only the `projects_dirs` keys in `wiki.toml`; `GET /files/...` and `GET /export-pdf` resolve paths with `realpath` containment inside the configured project folders and the wiki `docs/` directory, blocking traversal.
- **MCP stdio & optional network endpoints**: The 18-tool stdio MCP server (`benchbear mcp`), optional local Ollama endpoint (`127.0.0.1:11434`), and on-demand GitHub Releases update check (`GET /api/updates/check`, `benchbear check-update`) which sends no inventory or project data.

### Triage Expectations

- Submissions will be acknowledged and triaged as quickly as possible.
- Verified fixes will be published with a release tag and a security advisory before details are made public.
- Please include the affected version, platform, a minimal reproducer, and any relevant crash output or file sample.
