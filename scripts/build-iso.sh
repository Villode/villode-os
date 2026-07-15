#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
work_dir="${VILLODE_WORK_DIR:-$repo_dir/work}"
out_dir="${VILLODE_OUT_DIR:-$repo_dir/out}"

command -v mkarchiso >/dev/null 2>&1 || {
    echo "缺少 archiso。请先执行：sudo pacman -S --needed archiso" >&2
    exit 69
}

"$repo_dir/scripts/prepare-release.sh"
mkdir -p "$work_dir" "$out_dir"

exec sudo mkarchiso -v -r -w "$work_dir" -o "$out_dir" "$repo_dir/profile"
