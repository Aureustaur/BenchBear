# Send to BenchBear Privacy Policy

**Effective date:** 8 December 2026

Send to BenchBear is a browser extension for Chrome and Firefox. It sends the page you are viewing to a BenchBear inventory server that you run yourself.

## What the extension does with page data

When you click the toolbar button, choose **Send page to BenchBear** from the right-click menu, or use the extension shortcut, the extension reads the current page's address and HTML and sends them to the BenchBear server configured in its options. Firefox uses **Alt+Shift+B** by default; Chrome reserves that shortcut, so assign one at `chrome://extensions/shortcuts`. By default the server is `http://127.0.0.1:8090`, on your own computer.

The extension developer does not receive, collect, store, sell, or share this data. There are no analytics, telemetry, advertising, accounts, or developer-operated servers. Page content goes only to the BenchBear instance you control.

## What is stored

- The extension stores only the BenchBear server address you configure, using the browser's local extension storage.
- It keeps no browsing history and no copy of captured pages.
- Captured pages are saved in your BenchBear database on your machine. You control that data and can delete it from BenchBear.

## Permissions

- **activeTab** and, on Chrome, **scripting** — read the current tab only after you invoke the extension.
- **storage** — remember the configured server address.
- **contextMenus** — add the right-click menu item.
- **notifications** — tell you whether BenchBear accepted the page.
- **Access to `127.0.0.1`, `localhost`, and `*.localhost`** — send the capture to BenchBear running on your machine.
- **Optional access to other sites** — requested only if you configure BenchBear at a LAN address, such as a home server. Declining leaves local use working, and you can revoke it in the browser's extension settings.

## Third parties

None. The extension does not share data with third parties, does not use it for advertising or creditworthiness, and does not transfer it anywhere except to the BenchBear server you configure.

## Changes

If this policy changes, the updated version will be published in this repository with a new effective date.

## Contact

Aureus K'Tharr — space-bear-taur@proton.me
