#!/usr/bin/env fish
# Exports an up-to-date portable snapshot and copies it to the Wayland clipboard (wl-copy)
# for sharing inventory/BOM context in chats.

set -l wiki_dir (cd (dirname (status -f))/..; pwd)
set -l snap "$wiki_dir/data/snapshot.json"

if test -x "$wiki_dir/target/release/benchbear"
    "$wiki_dir/target/release/benchbear" --wiki-root "$wiki_dir" export --format snapshot >/dev/null
else if test -x "$wiki_dir/target/release/parts-wiki"
    "$wiki_dir/target/release/parts-wiki" --wiki-root "$wiki_dir" export --format snapshot >/dev/null
end

if test -f "$snap"
    if type -q wl-copy
        wl-copy < "$snap"
        echo ":: Copied $snap to clipboard via wl-copy."
    else
        echo ":: Snapshot ready at $snap (wl-copy not installed)."
    end
else
    echo ":: Snapshot not found at $snap"
    exit 1
end
