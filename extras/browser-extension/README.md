# Send to BenchBear (Chrome & Firefox extension)

Adds a toolbar button, a right-click menu item, and a configurable shortcut. Each one sends the product page you have open to BenchBear and opens **Add Part** with the fields already filled in.

Firefox uses **Alt+Shift+B** by default. Chrome reserves that shortcut, so assign your own at `chrome://extensions/shortcuts`. The toolbar button and right-click menu work without a shortcut.

It works on Amazon and other stores that block BenchBear's own fetch, because it sends the page your browser already loaded.

If a BenchBear tab is already open, the extension reuses it: it picks the tab nearest to the product page (same window first), switches to it, and fills in Add Part without reloading, so active filters and scroll position are kept. If you are halfway through adding or editing a part, it asks before replacing that form. With no BenchBear tab open it opens one next to the product tab, and it treats `127.0.0.1` and `localhost` on the same port as the same BenchBear.

## Install

Build the packages first (see [Build and sign](#build-and-sign)); the script writes loadable folders and ZIPs to `dist/extension/`.

### Firefox

Release Firefox only installs extensions signed by Mozilla.

**Signed build:** download `send-to-benchbear-firefox-<version>-signed.xpi` from the [latest release](https://github.com/Aureustaur/BenchBear/releases/latest), open it in Firefox, and confirm the install. This works in release Firefox.

**Temporary test:** open `about:debugging#/runtime/this-firefox`, click **Load Temporary Add-on…**, and pick `dist/extension/firefox/manifest.json`. Firefox removes it when it restarts.

**Firefox Developer Edition, Nightly, or ESR:** set `xpinstall.signatures.required` to `false` in `about:config`, then install the unsigned `send-to-benchbear-firefox-<version>.zip` renamed to `.xpi`.

### Chrome

**Load unpacked (no signing needed):** open `chrome://extensions`, enable **Developer mode**, click **Load unpacked**, and pick `dist/extension/chrome`. Reload the extension from that page after changing its source.

**Chrome Web Store:** upload `dist/extension/send-to-benchbear-chrome-<version>.zip` in the [Chrome Web Store Developer Dashboard](https://chrome.google.com/webstore/devconsole). Google signs store installs; Chrome stable does not accept self-signed `.crx` files, so the store is how a normal Chrome install is signed and distributed.

**Shortcut:** Chrome reserves **Alt+Shift+B**, so it cannot use that shortcut. Open `chrome://extensions/shortcuts` and assign a shortcut to **Send to BenchBear**.

Chrome uses Manifest V3 and Firefox uses Manifest V2, both built from the same shared `background.js`, `options.html`, and icons.

## Build and sign

```sh
bash packaging/build-browser-extension.sh          # unpacked folders + ZIPs
bash packaging/build-browser-extension.sh --lint   # validate the Firefox build with web-ext
```

Output in `dist/extension/`:

| File | Use |
| :--- | :--- |
| `firefox/` | Temporary add-on or unsigned build |
| `chrome/` | **Load unpacked** in Chrome |
| `send-to-benchbear-firefox-<version>.zip` | AMO upload source / unsigned Firefox build |
| `send-to-benchbear-chrome-<version>.zip` | Chrome Web Store upload |

### Firefox signing (AMO)

Mozilla signs both public (listed) and self-hosted (unlisted) add-ons. Create API credentials at <https://addons.mozilla.org/developers/addon/api/key/>, then:

```sh
export AMO_JWT_ISSUER='user:12345:67'
export AMO_JWT_SECRET='...'

# Self-distributed signed build (not shown on addons.mozilla.org)
bash packaging/build-browser-extension.sh --sign
# -> dist/extension/send-to-benchbear-firefox-<version>-signed.xpi

# Public listing on addons.mozilla.org (uses amo-metadata.json)
bash packaging/build-browser-extension.sh --listed
```

`web-ext` is used from `PATH` when installed, otherwise the script runs it through `npx`. Set `WEB_EXT_VERSION` to pin a different `web-ext` major. Bump the version in **both** manifests before every signing request: AMO rejects a version it has already signed.

Each signed version is recorded in `signed-versions.txt`; commit that change. Versions listed there are never resubmitted, the build script refuses to sign them again, and the release workflow reuses their signed XPI from the matching `extension-v<version>` GitHub release. Remove a line only after confirming AMO does not already have that version. The release workflow signs automatically when the `AMO_JWT_ISSUER` and `AMO_JWT_SECRET` repository secrets are set, and attaches the signed `.xpi` and the Chrome ZIP to the GitHub release.

The Firefox manifest declares `data_collection_permissions` as `none`, which AMO requires for new submissions. If you ever add analytics or remote calls beyond the user's own BenchBear server, update that declaration.

## Configure

The extension sends to `http://127.0.0.1:8090` (BenchBear's `port_inventory`) by default. To change it, open the extension's options page (Firefox: **Add-ons → Send to BenchBear → Options**; Chrome: **Extensions → Send to BenchBear → Details → Extension options**). A LAN address asks for one extra host permission.

## Privacy

The extension sends page content only to the BenchBear server you configure; the developer collects nothing. Use [PRIVACY.md](PRIVACY.md) as the Chrome Web Store privacy policy URL.

## No extension?

In the Add Part dialog, click **Paste HTML** and drag the **Send to BenchBear** button onto your bookmarks toolbar. That bookmarklet does the same job, but it opens a new tab each time; a bookmark on another website cannot reliably find and reuse an existing BenchBear tab.
