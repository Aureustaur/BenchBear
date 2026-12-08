// Send to BenchBear: grabs the page you already have open (your own browser
// session) and hands it to the local BenchBear server's /api/capture endpoint.
// One script for both Firefox (MV2, `browser.*`) and Chrome (MV3 service worker, `chrome.*`).
const ext = globalThis.browser ?? globalThis.chrome;
const actionApi = ext.action ?? ext.browserAction;
const DEFAULT_SERVER = "http://127.0.0.1:8090";

async function getServer() {
  const { server } = await ext.storage.local.get("server");
  return String(server || DEFAULT_SERVER).replace(/\/+$/, "");
}

function notify(message) {
  ext.notifications.create({
    type: "basic",
    iconUrl: ext.runtime.getURL("icons/icon-128.png"),
    title: "Send to BenchBear",
    message
  });
}

// Run a self-contained function in a tab and return its result.
async function runInTab(tabId, func, args = []) {
  if (ext.scripting) {
    const [res] = await ext.scripting.executeScript({ target: { tabId }, func, args });
    return res ? res.result : undefined;
  }
  const [res] = await ext.tabs.executeScript(tabId, {
    code: `(${func.toString()})(...${JSON.stringify(args)})`
  });
  return res;
}

function grabPage() {
  return { url: location.href, html: "<!DOCTYPE html>" + document.documentElement.outerHTML };
}

function deliverCapture(id) {
  if (document.documentElement.dataset.bbCapture !== "1") return false;
  window.postMessage({ type: "benchbear-capture", id }, location.origin);
  return true;
}

// Origins that count as "this BenchBear": the configured one, plus the
// 127.0.0.1 <-> localhost alias on the same port.
function benchBearOrigins(server) {
  const u = new URL(server);
  const out = new Set([u.origin]);
  const port = u.port ? ":" + u.port : "";
  if (u.hostname === "127.0.0.1") out.add(u.protocol + "//localhost" + port);
  if (u.hostname === "localhost") out.add(u.protocol + "//127.0.0.1" + port);
  return out;
}

// Pick the already-open BenchBear tab closest to the tab the page came from:
// same window first (nearest by tab position), then the most recently used elsewhere.
async function findNearestBenchBearTab(server, fromTab) {
  const origins = benchBearOrigins(server);
  const tabs = (await ext.tabs.query({})).filter(t => {
    try { return origins.has(new URL(t.url).origin); } catch (_) { return false; }
  });
  if (!tabs.length) return null;
  tabs.sort((a, b) => {
    const aw = a.windowId === fromTab.windowId ? 0 : 1;
    const bw = b.windowId === fromTab.windowId ? 0 : 1;
    if (aw !== bw) return aw - bw;
    if (aw === 0) return Math.abs(a.index - fromTab.index) - Math.abs(b.index - fromTab.index);
    return (b.lastAccessed || 0) - (a.lastAccessed || 0);
  });
  return tabs[0];
}

async function openInBenchBear(server, data, fromTab) {
  const target = await findNearestBenchBearTab(server, fromTab);
  if (!target) {
    await ext.tabs.create({ url: server + data.open_url, index: fromTab.index + 1, windowId: fromTab.windowId });
    return;
  }
  // Hand the capture to the running page without reloading it. Pages from
  // older BenchBear builds (or unloaded tabs) can't receive it, so navigate those.
  let delivered = false;
  try {
    delivered = (await runInTab(target.id, deliverCapture, [data.id])) === true;
  } catch (_) {}
  if (delivered) {
    await ext.tabs.update(target.id, { active: true });
  } else {
    await ext.tabs.update(target.id, { url: new URL(data.open_url, target.url).href, active: true });
  }
  await ext.windows.update(target.windowId, { focused: true });
}

async function sendTab(tab) {
  const server = await getServer();
  let page;
  try {
    page = await runInTab(tab.id, grabPage);
  } catch (e) {
    notify("Could not read this page (" + e.message + "). Browsers block extensions on some built-in pages.");
    return;
  }

  try {
    const res = await fetch(server + "/api/capture", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(page)
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok) throw new Error(data.error || "HTTP " + res.status);
    await openInBenchBear(server, data, tab);
  } catch (e) {
    notify("BenchBear at " + server + " did not accept the page: " + e.message +
      ". Check that BenchBear is running and the server address in the extension options.");
  }
}

actionApi.onClicked.addListener(sendTab);

// Recreate on every start (Firefox doesn't persist menus; removeAll avoids
// duplicate-id errors when Chrome restarts the service worker).
Promise.resolve(ext.contextMenus.removeAll()).then(() => {
  ext.contextMenus.create({
    id: "send-to-benchbear",
    title: "Send page to BenchBear",
    contexts: ["page", "link", "image"]
  });
});
ext.contextMenus.onClicked.addListener((info, tab) => {
  if (info.menuItemId === "send-to-benchbear") sendTab(tab);
});
