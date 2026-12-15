const ext = globalThis.browser ?? globalThis.chrome;
const DEFAULT_SERVER = "http://127.0.0.1:8090";
const input = document.getElementById("server");
const status = document.getElementById("status");

ext.storage.local.get("server").then(({ server }) => {
  input.value = server || DEFAULT_SERVER;
});

function clean() {
  return (input.value.trim() || DEFAULT_SERVER).replace(/\/+$/, "");
}

document.getElementById("save").addEventListener("click", async () => {
  const server = clean();
  let origin;
  try { origin = new URL(server).origin + "/*"; } catch (_) { status.textContent = "Invalid address."; return; }
  // Non-localhost addresses (e.g. a LAN box) need an extra host permission.
  if (!/^http:\/\/(127\.0\.0\.1|localhost|[^/]+\.localhost)(:\d+)?$/.test(server)) {
    const ok = await ext.permissions.request({ origins: [origin] });
    if (!ok) { status.textContent = "Permission denied for " + origin; return; }
  }
  await ext.storage.local.set({ server });
  status.textContent = "Saved.";
});

document.getElementById("test").addEventListener("click", async () => {
  try {
    const r = await fetch(clean() + "/api/health");
    status.textContent = r.ok ? "Connected to BenchBear." : "HTTP " + r.status;
  } catch (e) {
    status.textContent = "Could not reach " + clean() + ": " + e.message;
  }
});
