#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
profile_root="$repo_dir/profile/airootfs"
stage="$profile_root/opt/villode"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/villode-os/sources"
manifest="$repo_dir/release/components.tsv"
channel_repo="https://github.com/Villode/villode-caelestia.git"
channel_commit="$(sed -n '1p' "$repo_dir/release/channel.commit")"

command -v git >/dev/null 2>&1 || {
    echo "prepare-release requires git" >&2
    exit 69
}
command -v rsync >/dev/null 2>&1 || {
    echo "prepare-release requires rsync" >&2
    exit 69
}

mkdir -p "$cache" "$stage/sources" "$stage/release"

checkout_locked() {
    local id="$1" remote="$2" commit="$3" directory="$cache/$id"
    if [[ ! -d "$directory/.git" ]]; then
        rm -rf "$directory"
        git init -q "$directory"
        git -C "$directory" remote add origin "$remote"
    else
        git -C "$directory" remote set-url origin "$remote"
    fi
    if [[ "$(git -C "$directory" rev-parse HEAD 2>/dev/null || true)" != "$commit" ]]; then
        git -C "$directory" fetch -q --depth=1 origin "$commit"
        git -C "$directory" checkout -q --detach FETCH_HEAD
    fi
    rm -rf "$stage/sources/$id"
    cp -a "$directory" "$stage/sources/$id"
}

while IFS=$'\t' read -r id remote commit _name; do
    [[ -z "$id" || "$id" == \#* ]] && continue
    checkout_locked "$id" "$remote" "$commit"
done < "$manifest"

channel_cache="$cache/channel"
if [[ ! -d "$channel_cache/.git" ]]; then
    rm -rf "$channel_cache"
    git init -q "$channel_cache"
    git -C "$channel_cache" remote add origin "$channel_repo"
else
    git -C "$channel_cache" remote set-url origin "$channel_repo"
fi
git -C "$channel_cache" fetch -q --depth=1 origin "$channel_commit"
git -C "$channel_cache" checkout -q --detach FETCH_HEAD

rsync -a --delete --exclude='.git' "$channel_cache/" "$stage/release/"
install -m644 "$manifest" "$stage/release/components.tsv"

# Caelestia's native QML modules are not available in the official Arch
# repositories yet. Bootstrap the first ISO from the locally installed,
# version-pinned fork runtime. These generated binaries are intentionally
# excluded from Git; a signed Villode package repository will replace this
# bootstrap step before the first public release.
qml_root="$profile_root/usr/lib/qt6/qml"
for module in Caelestia M3Shapes; do
    source_module="/usr/lib/qt6/qml/$module"
    [[ -d "$source_module" ]] || {
        echo "Missing local Caelestia runtime module: $source_module" >&2
        exit 69
    }
    rm -rf "$qml_root/$module"
    mkdir -p "$qml_root"
    cp -a "$source_module" "$qml_root/$module"
done

libcava="$(ldconfig -p | awk '/libcava\.so\.0 / && !found { print $NF; found=1 }')"
[[ -n "$libcava" && -f "$libcava" ]] || {
    echo "Missing local Caelestia runtime dependency: libcava.so.0" >&2
    exit 69
}
mkdir -p "$profile_root/usr/lib"
cp -a "$(readlink -f "$libcava")" "$profile_root/usr/lib/"
ln -sfn "$(basename "$(readlink -f "$libcava")")" \
    "$profile_root/usr/lib/libcava.so.0"

# Caelestia uses Material Symbols ligatures for its iconography. Without the
# font, icon names such as "terminal" and "settings" render as English text.
# These AUR fonts are staged from the pinned local packages for the bootstrap
# ISO, alongside the native Caelestia runtime above.
font_root="$profile_root/usr/share/fonts/TTF"
mkdir -p "$font_root"
for pattern in \
    'MaterialSymbols*.ttf' \
    'Rubik*.ttf' \
    'CaskaydiaCoveNerdFont*.ttf'; do
    found=false
    for font in /usr/share/fonts/TTF/$pattern; do
        [[ -f "$font" ]] || continue
        cp -a "$font" "$font_root/"
        found=true
    done
    $found || {
        echo "Missing required Live font pattern: $pattern" >&2
        exit 69
    }
done

printf 'Prepared Villode release at %s\n' "$stage"
