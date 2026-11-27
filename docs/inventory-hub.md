---
hide:
  - toc
---

# BenchBear — Inventory, Locations, Suppliers &amp; Barcodes

Manage parts, storage bins/locations, suppliers, unit costs, BOM shortages, and printable 1D/2D thermal barcode labels directly inside the live Rust Inventory Hub.

<div style="display:flex;flex-wrap:wrap;gap:10px;margin:12px 0 16px 0">
  <a id="open-inv-direct" href="http://127.0.0.1:8090/" target="_blank" rel="noopener" class="md-button md-button--primary">Open Fullscreen Inventory App</a>
  <a href="../inventory/valuation/" class="md-button">Valuation &amp; Reorder Sheet</a>
  <a href="../inventory/locations/" class="md-button">Locations &amp; Bins</a>
  <a href="../inventory/suppliers/" class="md-button">Suppliers</a>
</div>

<iframe id="inventory-hub-frame" src="http://127.0.0.1:8090/" title="Projects and Parts Inventory Hub" style="width:100%;height:82vh;min-height:680px;border:1px solid #2c3342;border-radius:8px;background:#111317;"></iframe>

<script>
(function () {
  var host = window.location.hostname || "127.0.0.1";
  var url = window.location.protocol + "//" + host + ":8090/";
  var frame = document.getElementById("inventory-hub-frame");
  var link = document.getElementById("open-inv-direct");
  if (frame && frame.src !== url) frame.src = url;
  if (link) link.href = url;
})();
</script>
