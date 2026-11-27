# BenchBear & Kodiak Integration Notes

BenchBear runs standalone while remaining drop-in compatible with Kodiak's `ProjectsWiki/`.

## Configuration Lookup Order (`wiki_config.py` & `src/config.rs`)
1. Explicit `--wiki-root` / `--data-dir` / `WIKI_CONFIG`
2. `~/.config/benchbear/wiki.toml`
3. `./wiki.toml`
4. `~/.config/projects-parts-wiki/wiki.toml`
5. `~/.config/kodiak/wiki.toml` (automatic fallback when embedded in Kodiak)

## Syncing Inventory Features Back to Kodiak
Run:
```bash
./scripts/sync_to_kodiak.sh /path/to/Kodiak/ProjectsWiki
```
Then build inside Kodiak's `ProjectsWiki/`:
```bash
cd /path/to/Kodiak/ProjectsWiki && cargo build --release
```
