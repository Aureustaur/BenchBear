#!/usr/bin/env bash
# Build the Send to BenchBear browser extension for Chrome and Firefox.
# The Firefox build can be signed by Mozilla on addons.mozilla.org (AMO).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$ROOT_DIR/extras/browser-extension"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/dist/extension}"
WEB_EXT_VERSION="${WEB_EXT_VERSION:-10}"
SIGN=0
CHANNEL="unlisted"
LINT=0

usage() {
    cat <<'EOF'
Usage: packaging/build-browser-extension.sh [options]

Builds loadable extension folders and store-ready ZIPs for Chrome and Firefox in
dist/extension/. The Firefox build can be signed by Mozilla on addons.mozilla.org.

Options:
  --sign            Sign the Firefox build for self-distribution (unlisted).
  --listed          Sign the Firefox build for a public AMO listing.
  --lint            Validate the Firefox build with web-ext lint.
  --out DIR         Write artifacts to DIR instead of dist/extension.
  -h, --help        Show this help.

Signing reads AMO API credentials from AMO_JWT_ISSUER and AMO_JWT_SECRET
(or WEB_EXT_API_KEY and WEB_EXT_API_SECRET). Bump the version in both manifests
before each signing request; AMO rejects a version it has already signed.
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --sign)
            SIGN=1
            ;;
        --listed)
            SIGN=1
            CHANNEL="listed"
            ;;
        --lint)
            LINT=1
            ;;
        --out)
            if [ $# -lt 2 ]; then
                echo "error: --out needs a directory" >&2
                exit 2
            fi
            OUT_DIR="$2"
            shift
            ;;
        -h | --help)
            usage
            exit 0
            ;;
        *)
            echo "error: unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
    shift
done

read_version() {
    sed -n 's/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' "$1" | head -n1
}

FIREFOX_VERSION="$(read_version "$SRC_DIR/manifest.firefox.json")"
CHROME_VERSION="$(read_version "$SRC_DIR/manifest.chrome.json")"
if [ -z "$FIREFOX_VERSION" ] || [ -z "$CHROME_VERSION" ]; then
    echo "error: could not read the version from the extension manifests" >&2
    exit 1
fi
if [ "$FIREFOX_VERSION" != "$CHROME_VERSION" ]; then
    echo "error: manifest versions differ (Firefox $FIREFOX_VERSION, Chrome $CHROME_VERSION); keep them in sync" >&2
    exit 1
fi
VERSION="$FIREFOX_VERSION"
SIGNED_VERSIONS_FILE="$SRC_DIR/signed-versions.txt"

if [ "$SIGN" -eq 1 ] && grep -qxF "$VERSION" "$SIGNED_VERSIONS_FILE" 2>/dev/null; then
    echo "error: extension $VERSION is listed in signed-versions.txt as already signed." >&2
    echo "AMO rejects duplicate versions. Bump both manifests to sign a new version, or remove" >&2
    echo "the line only if addons.mozilla.org does not actually have that version." >&2
    exit 1
fi

# Both browsers require the manifest to be named manifest.json at the extension
# root, so each build gets its own folder with the shared scripts copied in.
stage_build() {
    local browser="$1"
    local dest="$OUT_DIR/$browser"
    rm -rf "$dest"
    mkdir -p "$dest/icons"
    install -m644 "$SRC_DIR/manifest.$browser.json" "$dest/manifest.json"
    install -m644 \
        "$SRC_DIR/background.js" \
        "$SRC_DIR/options.html" \
        "$SRC_DIR/options.js" \
        "$SRC_DIR/icon.svg" \
        "$dest/"
    install -m644 "$SRC_DIR"/icons/*.png "$dest/icons/"
}

zip_build() {
    local browser="$1"
    local zip_path="$OUT_DIR/send-to-benchbear-$browser-$VERSION.zip"
    rm -f "$zip_path"
    (cd "$OUT_DIR/$browser" && zip -qr -X "$zip_path" .)
    echo "built  $zip_path"
}

web_ext() {
    if command -v web-ext >/dev/null 2>&1; then
        web-ext "$@"
    else
        npx --yes "web-ext@$WEB_EXT_VERSION" "$@"
    fi
}

mkdir -p "$OUT_DIR"
rm -rf "$OUT_DIR/firefox" "$OUT_DIR/chrome" "$OUT_DIR/artifacts"
stage_build firefox
stage_build chrome
zip_build firefox
zip_build chrome

if [ "$LINT" -eq 1 ]; then
    echo "linting Firefox build"
    web_ext lint --source-dir "$OUT_DIR/firefox"
fi

if [ "$SIGN" -eq 1 ]; then
    API_KEY="${AMO_JWT_ISSUER:-${WEB_EXT_API_KEY:-}}"
    API_SECRET="${AMO_JWT_SECRET:-${WEB_EXT_API_SECRET:-}}"
    if [ -z "$API_KEY" ] || [ -z "$API_SECRET" ]; then
        echo "error: Firefox signing needs AMO API credentials." >&2
        echo "Create them at https://addons.mozilla.org/developers/addon/api/key/ and export" >&2
        echo "AMO_JWT_ISSUER and AMO_JWT_SECRET before running with --sign." >&2
        exit 1
    fi
    echo "submitting Firefox build $VERSION to AMO ($CHANNEL)"
    sign_args=(
        sign
        --channel="$CHANNEL"
        --source-dir "$OUT_DIR/firefox"
        --artifacts-dir "$OUT_DIR/artifacts"
    )
    if [ "$CHANNEL" = "listed" ]; then
        sign_args+=(--amo-metadata "$SRC_DIR/amo-metadata.json")
    fi
    # web-ext reads these from the environment; passing them as arguments
    # would expose the secret to anyone who can run `ps`.
    WEB_EXT_API_KEY="$API_KEY" WEB_EXT_API_SECRET="$API_SECRET" web_ext "${sign_args[@]}"
    signed_xpi="$(find "$OUT_DIR/artifacts" -maxdepth 1 -name '*.xpi' -print -quit)"
    if [ -z "$signed_xpi" ]; then
        echo "error: AMO signing finished but produced no .xpi in $OUT_DIR/artifacts" >&2
        exit 1
    fi
    signed_out="$OUT_DIR/send-to-benchbear-firefox-$VERSION-signed.xpi"
    mv -f "$signed_xpi" "$signed_out"
    echo "signed $signed_out"
    if ! grep -qxF "$VERSION" "$SIGNED_VERSIONS_FILE" 2>/dev/null; then
        printf '%s\n' "$VERSION" >> "$SIGNED_VERSIONS_FILE"
        echo "recorded $VERSION in signed-versions.txt; commit it so future releases skip AMO."
    fi
fi

echo
echo "Extension $VERSION is ready in $OUT_DIR"
