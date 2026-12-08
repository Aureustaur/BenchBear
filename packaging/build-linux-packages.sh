#!/usr/bin/env bash
# Package BenchBear Linux x86_64 release artifacts: .tar.gz, .deb, and .rpm
set -euo pipefail

VER="${1:?Usage: build-linux-packages.sh <version> <tag> <binary_path>}"
TAG="${2:?Usage: build-linux-packages.sh <version> <tag> <binary_path>}"
BIN_PATH="${3:?Usage: build-linux-packages.sh <version> <tag> <binary_path>}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

rm -rf dist && mkdir -p dist

copy_runtime_tree() {
    local dest="$1"
    mkdir -p "$dest/docs" "$dest/projects" "$dest/configs" "$dest/inventory"
    install -m755 wiki.sh "$dest/wiki.sh"
    install -m644 wiki_server.py wiki_config.py sync_api.py wiki_pdf.py make_wiki.py build_wiki.py \
                 rebuild_accurate_docs.py inspect_projects.py config.example.toml \
                 mkdocs.example.yml README.md LICENSE "$dest/"
    cp -r configs/* "$dest/configs/"
    cp -r inventory/* "$dest/inventory/"
    install -m644 docs/benchbear-icon.png docs/extra.css docs/extra.js \
                 docs/index.md docs/inventory-hub.md docs/demo-project.md docs/settings.md "$dest/docs/"
    install -m644 projects/demo-project.md projects/rover.md "$dest/projects/"
}

# 1. Portable Linux x86_64 tarball
STAGE_TAR="benchbear-${TAG}-linux-x86_64"
mkdir -p "dist/${STAGE_TAR}"
install -m755 "$BIN_PATH" "dist/${STAGE_TAR}/benchbear"
copy_runtime_tree "dist/${STAGE_TAR}"
tar -C dist -czf "dist/${STAGE_TAR}.tar.gz" "${STAGE_TAR}"
rm -rf "dist/${STAGE_TAR}"

# 2. Debian / Ubuntu .deb
if command -v dpkg-deb >/dev/null 2>&1; then
    DEB_ROOT="dist/deb_pkg"
    mkdir -p "${DEB_ROOT}/DEBIAN" \
             "${DEB_ROOT}/usr/bin" \
             "${DEB_ROOT}/usr/share/benchbear" \
             "${DEB_ROOT}/usr/share/applications" \
             "${DEB_ROOT}/usr/share/pixmaps" \
             "${DEB_ROOT}/usr/share/doc/benchbear"

    install -m755 "$BIN_PATH" "${DEB_ROOT}/usr/bin/benchbear"
    install -m755 packaging/benchbear-wiki.sh "${DEB_ROOT}/usr/bin/benchbear-wiki"
    install -m644 packaging/benchbear.desktop "${DEB_ROOT}/usr/share/applications/benchbear.desktop"
    install -m644 docs/benchbear-icon.png "${DEB_ROOT}/usr/share/pixmaps/benchbear.png"
    install -m644 LICENSE "${DEB_ROOT}/usr/share/doc/benchbear/copyright"
    echo "${VER}" > "${DEB_ROOT}/usr/share/benchbear/.version"
    copy_runtime_tree "${DEB_ROOT}/usr/share/benchbear"

    cat > "${DEB_ROOT}/DEBIAN/control" <<EOF
Package: benchbear
Version: ${VER}
Section: electronics
Priority: optional
Architecture: amd64
Depends: python3
Recommends: zbar-tools
Maintainer: Aureus K'Tharr <space-bear-taur@proton.me>
Homepage: https://github.com/Aureustaur/BenchBear
Description: Local-first hardware projects wiki, parts inventory, and barcode labels
 BenchBear combines a MkDocs Material project wiki with a Rust inventory,
 supplier, BOM cost, thermal barcode label, and Phomemo printer engine.
EOF
    dpkg-deb --root-owner-group --build "${DEB_ROOT}" "dist/benchbear_${VER}_amd64.deb"
    rm -rf "${DEB_ROOT}"
fi

# 3. Fedora / RHEL / openSUSE .rpm
if command -v rpmbuild >/dev/null 2>&1; then
    RPM_TOP="$(pwd)/dist/rpmbuild"
    mkdir -p "${RPM_TOP}"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
    RPM_STAGE="benchbear-${VER}"
    mkdir -p "${RPM_TOP}/SOURCES/${RPM_STAGE}"
    install -m755 "$BIN_PATH" "${RPM_TOP}/SOURCES/${RPM_STAGE}/benchbear"
    install -m755 packaging/benchbear-wiki.sh "${RPM_TOP}/SOURCES/${RPM_STAGE}/benchbear-wiki"
    install -m644 packaging/benchbear.desktop "${RPM_TOP}/SOURCES/${RPM_STAGE}/benchbear.desktop"
    copy_runtime_tree "${RPM_TOP}/SOURCES/${RPM_STAGE}"
    tar -C "${RPM_TOP}/SOURCES" -czf "${RPM_TOP}/SOURCES/${RPM_STAGE}.tar.gz" "${RPM_STAGE}"

    cat > "${RPM_TOP}/SPECS/benchbear.spec" <<EOF
%define debug_package %{nil}
%define _build_id_links none

Name:           benchbear
Version:        ${VER}
Release:        1
Summary:        Local-first hardware projects wiki, parts inventory, and barcode labels
License:        GPL-3.0-only
URL:            https://github.com/Aureustaur/BenchBear
Source0:        %{name}-%{version}.tar.gz
Requires:       python3

%description
BenchBear combines a MkDocs Material project wiki with a standalone Rust engine
for inventory, storage bins, suppliers, BOM costs, barcodes, and Phomemo thermal printing.

%prep
%setup -q

%install
rm -rf %{buildroot}
install -Dm755 benchbear %{buildroot}/usr/bin/benchbear
install -Dm755 benchbear-wiki %{buildroot}/usr/bin/benchbear-wiki
install -Dm644 benchbear.desktop %{buildroot}/usr/share/applications/benchbear.desktop
install -Dm644 docs/benchbear-icon.png %{buildroot}/usr/share/pixmaps/benchbear.png
install -dm755 %{buildroot}/usr/share/benchbear/docs \
               %{buildroot}/usr/share/benchbear/projects \
               %{buildroot}/usr/share/benchbear/inventory \
               %{buildroot}/usr/share/benchbear/configs
echo "%{version}" > %{buildroot}/usr/share/benchbear/.version
install -m755 wiki.sh %{buildroot}/usr/share/benchbear/wiki.sh
install -m644 wiki_server.py wiki_config.py sync_api.py wiki_pdf.py make_wiki.py build_wiki.py \
             rebuild_accurate_docs.py inspect_projects.py config.example.toml \
             mkdocs.example.yml README.md LICENSE %{buildroot}/usr/share/benchbear/
cp -r configs/* %{buildroot}/usr/share/benchbear/configs/
cp -r inventory/* %{buildroot}/usr/share/benchbear/inventory/
install -m644 docs/benchbear-icon.png docs/extra.css docs/extra.js \
             docs/index.md docs/inventory-hub.md docs/demo-project.md docs/settings.md \
             %{buildroot}/usr/share/benchbear/docs/
install -m644 projects/demo-project.md projects/rover.md \
             %{buildroot}/usr/share/benchbear/projects/

%files
%defattr(-,root,root,-)
/usr/bin/benchbear
/usr/bin/benchbear-wiki
/usr/share/applications/benchbear.desktop
/usr/share/pixmaps/benchbear.png
/usr/share/benchbear

%changelog
* Fri Nov 27 2026 Aureus K'Tharr - ${VER}-1
- Initial cross-platform BenchBear RPM package
EOF
    rpmbuild --define "_topdir ${RPM_TOP}" -bb "${RPM_TOP}/SPECS/benchbear.spec"
    find "${RPM_TOP}/RPMS" -name '*.rpm' -exec cp -f {} dist/ \;
    rm -rf "${RPM_TOP}"
fi

ls -lh dist/
