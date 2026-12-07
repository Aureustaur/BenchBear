---
hide:
  - navigation
  - toc
---

# Settings

<p class="hero-subtitle">Workbench statistics, directory re-scans, startup service, and appearance preferences.</p>

<div id="bb-settings-app" class="bb-settings-grid">
  <section class="bb-settings-card">
    <div class="bb-settings-card__head">
      <h2>Appearance &amp; Explorer Defaults</h2>
      <span class="bb-settings-badge">Saved locally</span>
    </div>

    <div class="bb-setting-row">
      <div>
        <div class="bb-setting-label">Color Palette</div>
        <div class="bb-setting-desc">Applies across the Project Wiki, Explorer, and embedded Inventory Hub.</div>
      </div>
      <div class="bb-theme-segmented" role="group" aria-label="Color palette">
        <button type="button" id="bb-theme-dark" class="bb-seg-btn is-active" data-theme-choice="dark" aria-pressed="true">Dark (Default)</button>
        <button type="button" id="bb-theme-light" class="bb-seg-btn" data-theme-choice="light" aria-pressed="false">Light</button>
      </div>
    </div>

    <div class="bb-setting-row">
      <div>
        <div class="bb-setting-label"><label for="bb-pref-view">Default Explorer Layout</label></div>
        <div class="bb-setting-desc">Initial layout when opening the Project Explorer.</div>
      </div>
      <select id="bb-pref-view" class="explorer-select">
        <option value="grid">Grid</option>
        <option value="list">List</option>
      </select>
    </div>

    <div class="bb-setting-row">
      <div>
        <div class="bb-setting-label"><label for="bb-pref-sort">Default Explorer Sort</label></div>
        <div class="bb-setting-desc">Initial sort order for indexed workspace projects.</div>
      </div>
      <select id="bb-pref-sort" class="explorer-select">
        <option value="name-asc">A -&gt; Z</option>
        <option value="name-desc">Z -&gt; A</option>
        <option value="modified-desc">Modified (Newest)</option>
        <option value="created-desc">Created (Newest)</option>
        <option value="category">Category</option>
      </select>
    </div>
  </section>

  <section class="bb-settings-card">
    <div class="bb-settings-card__head">
      <h2>Workbench Stats &amp; Service Health</h2>
      <button type="button" id="bb-settings-refresh" class="explorer-btn explorer-btn--ghost">Refresh Stats</button>
    </div>

    <div class="bb-stat-grid">
      <div class="bb-stat-tile"><span>Projects</span><strong id="st-projects">-</strong></div>
      <div class="bb-stat-tile"><span>Categories</span><strong id="st-categories">-</strong></div>
      <div class="bb-stat-tile"><span>Inventory SKUs</span><strong id="st-skus">-</strong></div>
      <div class="bb-stat-tile"><span>Total Units</span><strong id="st-units">-</strong></div>
      <div class="bb-stat-tile"><span>Inventory Value</span><strong id="st-value">-</strong></div>
      <div class="bb-stat-tile"><span>Low Stock</span><strong id="st-low">-</strong></div>
      <div class="bb-stat-tile"><span>Storage Bins</span><strong id="st-bins">-</strong></div>
      <div class="bb-stat-tile"><span>Project BOMs</span><strong id="st-boms">-</strong></div>
      <div class="bb-stat-tile"><span>Database Size</span><strong id="st-db-size">-</strong></div>
      <div class="bb-stat-tile"><span>Part Media</span><strong id="st-images-size">-</strong></div>
    </div>

    <dl class="bb-kv-list">
      <div><dt>Inventory Engine (:8090)</dt><dd id="st-svc-inv">Checking...</dd></div>
      <div><dt>Sync Control API (:8765)</dt><dd id="st-svc-sync">Checking...</dd></div>
      <div><dt>1D Barcode Decoder (zbar)</dt><dd id="st-svc-zbar">Checking...</dd></div>
      <div><dt>SQLite Database</dt><dd id="st-db-path" class="bb-mono">-</dd></div>
      <div><dt>Data Directory</dt><dd id="st-data-dir" class="bb-mono">-</dd></div>
      <div><dt>Storage Breakdown</dt><dd id="st-storage-detail" class="bb-mono">-</dd></div>
      <div><dt>Wiki Docs Size</dt><dd id="st-wiki-size" class="bb-mono">-</dd></div>
    </dl>
  </section>

  <div class="bb-settings-stack">
    <section class="bb-settings-card bb-settings-card--compact">
      <div class="bb-settings-card__head">
        <h2>Startup &amp; Updates</h2>
        <span id="st-boot-status" class="bb-settings-badge">Checking...</span>
      </div>

      <div class="bb-setting-row">
        <div>
          <div class="bb-setting-label">Start BenchBear at Boot</div>
          <div class="bb-setting-desc">Manage the background <code>benchbear.service</code> user systemd unit.</div>
        </div>
        <button type="button" id="bb-settings-boot-btn" class="explorer-btn explorer-btn--ghost" aria-pressed="false">Toggle Boot Service</button>
      </div>

      <div class="bb-setting-row">
        <div>
          <div class="bb-setting-label">Installed Version: <span id="st-version" class="bb-mono">-</span></div>
          <div class="bb-setting-desc">Checks GitHub Releases on demand (no telemetry or project data sent).</div>
        </div>
        <button type="button" id="bb-settings-update-btn" class="explorer-btn explorer-btn--ghost">Check for Updates</button>
      </div>

      <div id="st-update-result" class="bb-settings-note" hidden></div>
    </section>

    <section class="bb-settings-card">
      <div class="bb-settings-card__head">
        <h2>Scans, Sync &amp; Maintenance</h2>
      </div>

      <div class="bb-action-grid">
        <button type="button" id="bb-act-rescan" class="explorer-btn explorer-btn--accent">Re-scan Projects &amp; Catalog</button>
        <button type="button" id="bb-act-export" class="explorer-btn explorer-btn--ghost">Sync Markdown &amp; Snapshot</button>
        <button type="button" id="bb-act-audit" class="explorer-btn explorer-btn--ghost">Run Category Audit</button>
        <button type="button" id="bb-act-ai-build" class="explorer-btn explorer-btn--ghost">Build Missing AI Docs (Ollama)</button>
      </div>

      <div class="bb-setting-row bb-export-links-row">
        <div>
          <div class="bb-setting-label">Download Inventory Exports</div>
          <div class="bb-setting-desc">Single-file exports generated from the SQLite database.</div>
        </div>
        <div class="bb-export-links">
          <a id="bb-dl-md" class="explorer-btn explorer-btn--ghost" href="http://127.0.0.1:8090/api/export/download?format=md" download>Markdown</a>
          <a id="bb-dl-csv" class="explorer-btn explorer-btn--ghost" href="http://127.0.0.1:8090/api/export/download?format=csv" download>CSV</a>
          <a id="bb-dl-json" class="explorer-btn explorer-btn--ghost" href="http://127.0.0.1:8090/api/export/download?format=json" download>JSON</a>
        </div>
      </div>

      <div id="bb-settings-log" class="bb-settings-log" aria-live="polite">Ready.</div>
    </section>
  </div>

  <section class="bb-settings-card bb-settings-card--wide">
    <div class="bb-settings-card__head">
      <h2>Wiki Project Folders</h2>
      <span id="bb-folders-count" class="bb-settings-badge">Loading...</span>
    </div>

    <div class="bb-setting-desc">
      BenchBear scans every folder below for project workspaces and rebuilds the Project Explorer when folders change. Saved to <code id="bb-config-file">~/.config/benchbear/wiki.toml</code>.
    </div>

    <div id="bb-folders-list" class="bb-folders-list">
      <div class="bb-setting-desc">Loading configured folders...</div>
    </div>

    <form id="bb-folder-add-form" class="bb-folder-add-row">
      <input type="text" id="bb-folder-input" class="bb-folder-input" list="bb-folder-suggestions" placeholder="~/Projects or /path/to/another/folder" autocomplete="off" />
      <datalist id="bb-folder-suggestions"></datalist>
      <button type="button" id="bb-folder-browse-btn" class="explorer-btn explorer-btn--ghost">Browse...</button>
      <button type="submit" id="bb-folder-add-btn" class="explorer-btn explorer-btn--accent">+ Add Folder</button>
    </form>

    <dialog id="bb-folder-browser-dialog" class="wiki-modal bb-fb-modal" aria-labelledby="bb-fb-title">
      <div class="wiki-modal__header">
        <h3 id="bb-fb-title" class="wiki-modal__title">Browse Project Folders</h3>
        <div class="wiki-modal__actions">
          <button type="button" id="bb-fb-close" class="modal-close-btn" aria-label="Close folder browser">&times;</button>
        </div>
      </div>
      <div class="bb-fb-body">
        <div id="bb-fb-shortcuts" class="bb-fb-shortcuts"></div>
        <form id="bb-fb-nav-form" class="bb-fb-nav">
          <button type="button" id="bb-fb-up" class="explorer-btn explorer-btn--ghost">Up</button>
          <input type="text" id="bb-fb-path" class="bb-folder-input" autocomplete="off" aria-label="Current directory path" />
          <button type="submit" id="bb-fb-go" class="explorer-btn explorer-btn--ghost">Go</button>
        </form>
        <div class="bb-fb-meta">
          <span id="bb-fb-info" class="bb-setting-desc">Loading...</span>
          <label class="bb-fb-hidden-toggle">
            <input type="checkbox" id="bb-fb-show-hidden" />
            <span>Show hidden</span>
          </label>
        </div>
        <div id="bb-fb-error" class="bb-settings-note" hidden></div>
        <div id="bb-fb-list" class="bb-fb-list" role="list"></div>
      </div>
      <div class="bb-fb-footer">
        <button type="button" id="bb-fb-cancel" class="explorer-btn explorer-btn--ghost">Cancel</button>
        <button type="button" id="bb-fb-use" class="explorer-btn explorer-btn--ghost">Use Path</button>
        <button type="button" id="bb-fb-add" class="explorer-btn explorer-btn--accent">Add This Folder</button>
      </div>
    </dialog>
  </section>
</div>
