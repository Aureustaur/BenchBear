# Chrome Web Store listing: Send to BenchBear

Copy to paste into the Chrome Web Store Developer Dashboard when submitting the
extension. Package to upload: `dist/extension/send-to-benchbear-chrome-<version>.zip`
(current version in both manifests). Bump the version before every upload; the
store rejects versions that are not higher than the last one.

## Store listing

**Name**

```
Send to BenchBear
```

**Summary** (max 132 characters)

```
Send the product page you're viewing to your local BenchBear inventory, with the Add Part form already filled in.
```

**Detailed description**

```
Send to BenchBear sends the product page you are looking at straight into your own BenchBear inventory, so you do not have to copy HTML or retype part details.

BenchBear is a free, open-source, local-first app for hardware projects and parts inventory. You run it on your own computer; this extension talks only to that local server and does not work without BenchBear running.

HOW IT WORKS
- Open a product page on a store such as Amazon, Adafruit, SparkFun, LCSC, or DigiKey.
- Click the Send to BenchBear toolbar button, right-click and choose "Send page to BenchBear", or use your shortcut. Chrome reserves Alt+Shift+B, so set a shortcut at chrome://extensions/shortcuts.
- BenchBear opens Add Part with the product name, price, supplier, image, and other fields filled in from the page your browser already loaded.

MADE FOR REPEAT USE
- If a BenchBear tab is already open, the extension reuses the tab nearest the product page and keeps your filters and scroll position instead of reloading.
- If you are halfway through adding or editing a part, it asks before replacing that form.
- If no BenchBear tab is open, it opens one next to the product tab.
- 127.0.0.1 and localhost on the same port are treated as the same BenchBear.

PRIVACY
- No account, no analytics, no telemetry.
- Page content is sent only to the BenchBear server you configure, normally on your own machine.
- The developer receives nothing.

REQUIREMENTS
- BenchBear running locally (default http://127.0.0.1:8090). A different address can be set in the extension options.
- Chrome 102 or later.

Send to BenchBear is open source under the GPL-3.0 license:
https://github.com/Aureustaur/BenchBear
```

**Other listing fields**

| Field | Value |
| :--- | :--- |
| Category | Productivity |
| Language | English (United States) |
| Homepage URL | https://github.com/Aureustaur/BenchBear |
| Support URL | https://github.com/Aureustaur/BenchBear/issues |
| Privacy policy URL | https://github.com/Aureustaur/BenchBear/blob/main/extras/browser-extension/PRIVACY.md |
| Icon | 128px icon included in the package |
| Screenshots | At least one, 1280×800 or 640×400. A product page with the filled Add Part form is the strongest single shot. |
| Distribution | Unlisted (link-only, still store-signed and auto-updating) unless a public listing is wanted |

## Privacy practices

**Single purpose**

```
Send the page the user is viewing to the user's locally running BenchBear inventory app.
```

**Permission justifications**

| Permission | Justification |
| :--- | :--- |
| `activeTab` | Reads the current product page only after the user clicks the toolbar button, uses the context menu, or uses the assigned shortcut. Without it the extension cannot capture the page the user chose. |
| `scripting` | Runs a one-time function in the active tab, only after that user action, to collect the page URL and HTML for the user's local BenchBear server. |
| `storage` | Saves the user's BenchBear server address locally so they do not re-enter it. |
| `contextMenus` | Provides the right-click "Send page to BenchBear" action. |
| `notifications` | Tells the user whether BenchBear accepted the page or why the capture failed. |
| Host access: `http://127.0.0.1/*`, `http://localhost/*`, `http://*.localhost/*` | Required to POST the captured page to BenchBear, which runs on the user's own machine at `127.0.0.1:8090` by default. |
| Optional host access: `<all_urls>` | Optional only. Requested at runtime if the user configures a non-localhost BenchBear address, such as a home server. Local use works if it is declined. |

**Other answers**

- Remote code: **No**. All code is in the uploaded package; nothing is loaded or evaluated remotely.
- Data collection: the developer collects no data. The page URL and HTML are transmitted only to a server the user runs. Answer the questionnaire according to the definitions shown; `PRIVACY.md` discloses the local transfer either way.
- Limited use certification: yes.

## Before submitting

- One-time **$5** developer registration fee.
- **2-Step Verification** enabled on the Google account.
- EU **trader/non-trader** declaration.
- Review usually takes a few days and can run to a few weeks.
