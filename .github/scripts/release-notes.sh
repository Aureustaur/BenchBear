#!/usr/bin/env bash

set -euo pipefail

tag="${1:?usage: release-notes.sh TAG ARTIFACTS_DIR OUTPUT_FILE}"
artifacts="${2:?usage: release-notes.sh TAG ARTIFACTS_DIR OUTPUT_FILE}"
output="${3:?usage: release-notes.sh TAG ARTIFACTS_DIR OUTPUT_FILE}"
repo="${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is required}"
repo_url="https://github.com/${repo}"
version="${tag#v}"

changes="$(mktemp)"
asset_table="$(mktemp)"
cleanup() {
  rm -f "$changes" "$asset_table"
}
trap cleanup EXIT

if [ ! -f CHANGELOG.md ]; then
  echo "CHANGELOG.md is required to generate release notes." >&2
  exit 1
fi
if [ ! -d "$artifacts" ]; then
  echo "Artifact directory not found: $artifacts" >&2
  exit 1
fi

awk -v heading="## [${version}]" '
  index($0, heading) == 1 { found = 1; next }
  found && /^## / { exit }
  found { print }
' CHANGELOG.md | awk 'NF { started = 1 } started' > "$changes"

if [ ! -s "$changes" ]; then
  echo "CHANGELOG.md has no section for ${tag}." >&2
  exit 1
fi
if ! grep -q '^### ' "$changes"; then
  echo "CHANGELOG.md section for ${tag} has no categorized changes." >&2
  exit 1
fi

# GitHub renders a release body with hard line breaks. Reflow wrapped
# paragraphs and bullet items onto one line before publishing.
python3 - "$changes" <<'PY'
import re
import sys
from pathlib import Path

path = Path(sys.argv[1])
lines = path.read_text(encoding="utf-8").splitlines()
out = []
block = []
fence = False
bullet = re.compile(r"^\s*(?:[-*+] |\d+\. )")

def flush():
    if not block:
        return
    first = block[0].strip()
    if first.startswith(("#", "|", "<")):
        out.extend(block)
    else:
        out.append(" ".join([block[0].rstrip()] + [line.strip() for line in block[1:]]))
    block.clear()

for line in lines:
    if fence:
        out.append(line)
        if line.lstrip().startswith("```"):
            fence = False
        continue
    if line.lstrip().startswith("```"):
        flush()
        out.append(line)
        fence = True
        continue
    if not line.strip():
        flush()
        out.append("")
        continue
    if line.lstrip().startswith(("#", "|", "<")):
        flush()
        out.append(line)
        continue
    if bullet.match(line):
        flush()
        block = [line]
        continue
    if block:
        block.append(line)
    else:
        block = [line]
flush()
path.write_text("\n".join(out) + "\n", encoding="utf-8")
PY

total="$(awk '
  /^### / { in_section = 1; next }
  in_section && /^ *- / { count++ }
  END { print count + 0 }
' "$changes")"
if [ "$total" -eq 0 ]; then
  echo "CHANGELOG.md section for ${tag} has no change entries." >&2
  exit 1
fi

lead="$(awk '
  /^### / { in_section = 1; next }
  in_section && /^- / { sub(/^- /, ""); print; exit }
' "$changes")"
lead="$(printf '%s' "$lead" | sed -E 's/\[([^]]+)\]\([^)]*\)/\1/g; s/\*\*//g; s/`//g')"
lead="$(printf '%s' "$lead" | sed -E 's/\. .*//; s/:$//')"
if [ "${#lead}" -gt 120 ]; then
  lead="$(printf '%s' "$lead" | cut -c1-120)"
  lead="${lead% *}…"
fi
summary="This release contains ${total} categorized changes."
if [ -n "$lead" ]; then
  summary="${summary} Release highlight: ${lead}."
fi

checksum_files=()
if [ -f "${artifacts}/SHA256SUMS.txt" ]; then
  checksum_files+=("${artifacts}/SHA256SUMS.txt")
else
  while IFS= read -r f; do
    checksum_files+=("$f")
  done < <(find "$artifacts" -maxdepth 1 -name 'SHA256SUMS-*.txt' -print | sort)
fi

if [ "${#checksum_files[@]}" -eq 0 ]; then
  echo "No SHA256SUMS.txt or SHA256SUMS-*.txt files found in $artifacts." >&2
  exit 1
fi

{
  printf '| Asset | Size (bytes) | SHA-256 |\n'
  printf '| :--- | ---: | :--- |\n'
  cat "${checksum_files[@]}" \
    | awk 'NF >= 2 { print $2 "\t" $1 }' \
    | LC_ALL=C sort \
    | while IFS=$'\t' read -r asset checksum; do
        asset="${asset#\*}"
        asset="${asset#release/}"
        asset="${asset%$'\r'}"
        checksum="${checksum%$'\r'}"
        if ! printf '%s' "$checksum" | grep -Eq '^[0-9a-f]{64}$'; then
          echo "Invalid SHA-256 for ${asset}: ${checksum}" >&2
          exit 1
        fi
        if [ -f "${artifacts}/${asset}" ]; then
          size="$(wc -c < "${artifacts}/${asset}" | tr -d '[:space:]')"
        else
          size="-"
        fi
        printf '| [`%s`](%s/releases/download/%s/%s) | %s | `%s` |\n' \
          "$asset" "$repo_url" "$tag" "$asset" "$size" "$checksum"
      done
} > "$asset_table"

asset_count=$(( $(wc -l < "$asset_table") - 2 ))
if [ "$asset_count" -le 0 ]; then
  echo "No checksummed assets found in $artifacts." >&2
  exit 1
fi

join_platforms() {
  local count=$#
  local index=1
  local platform
  for platform in "$@"; do
    if [ "$index" -eq "$count" ] && [ "$count" -gt 1 ]; then
      printf ' and %s' "$platform"
    elif [ "$index" -gt 1 ]; then
      printf ', %s' "$platform"
    else
      printf '%s' "$platform"
    fi
    index=$((index + 1))
  done
}

has_linux=false
has_windows=false
has_macos=false
for asset in "$artifacts"/*; do
  [ -e "$asset" ] || continue
  name="$(basename "$asset")"
  case "$name" in
    benchbear-*linux-* | *.deb | *.rpm | *.pkg.tar.zst) has_linux=true ;;
    benchbear-*windows-* | *.zip) has_windows=true ;;
    benchbear-*macos-*) has_macos=true ;;
  esac
done
platforms=()
[ "$has_linux" = true ] && platforms+=("Linux")
[ "$has_windows" = true ] && platforms+=("Windows")
[ "$has_macos" = true ] && platforms+=("macOS")
platform_list="$(join_platforms "${platforms[@]}")"

previous_tag="$(git describe --tags --abbrev=0 --match 'v[0-9]*' "${tag}^" 2>/dev/null || true)"
if [ -n "$previous_tag" ]; then
  compare_base="$previous_tag"
  compare_label="${previous_tag}...${tag}"
else
  compare_base="$(git rev-list --max-parents=0 "$tag" | tail -n 1)"
  compare_label="Initial commit...${tag}"
fi
if [ -z "$compare_base" ]; then
  echo "Could not determine a base commit for the compare link." >&2
  exit 1
fi
compare_url="${repo_url}/compare/${compare_base}...${tag}"
readme_url="${repo_url}/blob/${tag}/README.md"
install_url="${readme_url}#install"
license_url="${repo_url}/blob/${tag}/LICENSE"
issues_url="${repo_url}/issues"
firefox_xpi="$(find "$artifacts" -maxdepth 1 -type f -name 'send-to-benchbear-firefox-*-signed.xpi' -print -quit)"
chrome_zip="$(find "$artifacts" -maxdepth 1 -type f -name 'send-to-benchbear-chrome-*.zip' -print -quit)"
firefox_name=""
chrome_name=""
[ -n "$firefox_xpi" ] && firefox_name="$(basename "$firefox_xpi")"
[ -n "$chrome_zip" ] && chrome_name="$(basename "$chrome_zip")"

{
  printf '<p align="center">\n'
  printf '  <img src="https://raw.githubusercontent.com/%s/%s/assets/benchbear-logo.svg" alt="BenchBear" width="440">\n' "$repo" "$tag"
  printf '</p>\n\n'
  printf '# BenchBear %s\n\n' "$tag"
  printf '%s\n\n' "$summary"
  printf -- '---\n\n'

  printf '## Download\n\n'
  printf '| Platform | Asset | Install / Run |\n'
  printf '| :--- | :--- | :--- |\n'
  printf '| Windows x64 | [`benchbear-%s-windows-x86_64.zip`](%s/releases/download/%s/benchbear-%s-windows-x86_64.zip) | Extract, then run `benchbear.bat` (or `benchbear.exe serve`) |\n' "$tag" "$repo_url" "$tag" "$tag"
  printf '| macOS Apple Silicon | [`benchbear-%s-macos-arm64.tar.gz`](%s/releases/download/%s/benchbear-%s-macos-arm64.tar.gz) | Extract, clear quarantine, then run `./wiki.sh start` |\n' "$tag" "$repo_url" "$tag" "$tag"
  printf '| Arch Linux | [`benchbear-%s-1-x86_64.pkg.tar.zst`](%s/releases/download/%s/benchbear-%s-1-x86_64.pkg.tar.zst) | `sudo pacman -U benchbear-%s-1-x86_64.pkg.tar.zst` |\n' "$version" "$repo_url" "$tag" "$version" "$version"
  printf '| Debian / Ubuntu / Mint | [`benchbear_%s_amd64.deb`](%s/releases/download/%s/benchbear_%s_amd64.deb) | `sudo apt install ./benchbear_%s_amd64.deb` |\n' "$version" "$repo_url" "$tag" "$version" "$version"
  printf '| Fedora / RHEL / openSUSE | [`benchbear-%s-1.x86_64.rpm`](%s/releases/download/%s/benchbear-%s-1.x86_64.rpm) | `sudo dnf install ./benchbear-%s-1.x86_64.rpm` |\n' "$version" "$repo_url" "$tag" "$version" "$version"
  printf '| Portable Linux x86_64 | [`benchbear-%s-linux-x86_64.tar.gz`](%s/releases/download/%s/benchbear-%s-linux-x86_64.tar.gz) | Extract, then run `./wiki.sh start` |\n\n' "$tag" "$repo_url" "$tag" "$tag"
  printf 'The macOS and Windows builds are unsigned. On macOS first launch, clear quarantine with `xattr -dr com.apple.quarantine .` inside the extracted folder. See the [install notes](%s) for details.\n\n' "$install_url"

  if [ -n "$firefox_name" ] || [ -n "$chrome_name" ]; then
    printf '## Browser extension (optional)\n\n'
    printf 'The **Send to BenchBear** extension sends the product page you already have open to BenchBear, including stores that block BenchBear'"'"'s own fetch. BenchBear must be running; the page opens in **Add Part** with the fields filled in.\n\n'
    if [ -n "$firefox_name" ]; then
      printf -- '- **Firefox 140+:** download [`%s`](%s/releases/download/%s/%s), open it in Firefox, and confirm the install. It is signed by Mozilla, so it installs in release Firefox.\n' "$firefox_name" "$repo_url" "$tag" "$firefox_name"
    fi
    if [ -n "$chrome_name" ]; then
      printf -- '- **Chrome 102+:** download [`%s`](%s/releases/download/%s/%s), unzip it, open `chrome://extensions`, enable **Developer mode**, click **Load unpacked**, and select the unzipped folder.\n' "$chrome_name" "$repo_url" "$tag" "$chrome_name"
    fi
    printf -- '- **Use it:** click the toolbar button, right-click the page and choose **Send page to BenchBear**, or use a shortcut. Firefox uses **Alt+Shift+B** by default. Chrome reserves that shortcut, so assign one at `chrome://extensions/shortcuts`. It sends to `http://127.0.0.1:8090` by default; change that in the extension options.\n\n'
  fi

  printf '## Related projects\n\n'
  printf 'ImageBear is the raster and vector image editor in the Bear Built family at [github.com/Aureustaur/ImageBear](https://github.com/Aureustaur/ImageBear).\n'
  printf 'InkBear is the painting-focused companion at [github.com/Aureustaur/InkBear](https://github.com/Aureustaur/InkBear).\n'
  printf 'CutBear is the sign-vinyl cutting companion at [github.com/Aureustaur/CutBear](https://github.com/Aureustaur/CutBear).\n\n'
  printf -- '---\n\n'

  printf '## Changes\n\n'
  cat "$changes"
  printf '\n---\n\n'

  printf '## Verification\n\n'
  printf 'Download the assets and `SHA256SUMS.txt` into one directory, then run:\n\n'
  printf '```sh\nsha256sum -c SHA256SUMS.txt --ignore-missing\n```\n\n'
  printf -- '- `cargo test --locked` passed for the tagged commit.\n'
  if [ "${#platforms[@]}" -gt 0 ]; then
    printf -- '- `cargo build --release --locked` completed on %s.\n\n' "$platform_list"
  else
    printf -- '- Release packaging completed for the assets below.\n\n'
  fi
  printf -- '---\n\n'

  printf '## Assets\n\n'
  cat "$asset_table"
  printf '\nSHA-256 digests are also published in [`SHA256SUMS.txt`](%s/releases/download/%s/SHA256SUMS.txt).\n\n' "$repo_url" "$tag"
  printf -- '---\n\n'

  printf '## License\n\n'
  printf 'BenchBear is released under the [GNU General Public License v3.0](%s) (`GPL-3.0-only`).\n\n' "$license_url"

  printf '## Privacy\n\n'
  printf 'BenchBear is local-first: no account, no telemetry, and no cloud backend. Local services bind to loopback by default, the URL scraper enforces strict SSRF guards against local/private addresses, local Ollama and the stdio MCP server are strictly optional, and the on-demand update check sends no inventory or project data. See the [security and privacy section](%s#security-and-privacy) in the README.\n\n' "$readme_url"

  printf '## Support\n\n'
  printf 'Report bugs and ask questions in the [issue tracker](%s).\n\n' "$issues_url"

  printf '## Compare\n\n'
  printf '**Full Changelog:** [%s](%s)\n' "$compare_label" "$compare_url"
} > "$output"
