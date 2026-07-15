#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_dir"

for script in scripts/*.sh profile/airootfs/usr/local/bin/*; do
    bash -n "$script"
done
bash -n profile/profiledef.sh

awk 'NF && $1 !~ /^#/ { if (seen[$1]++) { print "duplicate package: " $1; failed=1 } } END { exit failed }' \
    profile/packages.x86_64

while IFS=$'\t' read -r id remote commit _name; do
    [[ -z "$id" || "$id" == \#* ]] && continue
    [[ "$commit" =~ ^[0-9a-f]{40}$ ]] || {
        echo "invalid commit for $id: $commit" >&2
        exit 1
    }
    [[ "$remote" == https://github.com/Villode/* ]] || {
        echo "unexpected component remote for $id: $remote" >&2
        exit 1
    }
done < release/components.tsv

for required in \
    profile/profiledef.sh \
    profile/packages.x86_64 \
    profile/airootfs/etc/greetd/config.toml \
    profile/airootfs/usr/local/bin/start-villode-live; do
    [[ -e "$required" ]] || { echo "missing: $required" >&2; exit 1; }
done

if command -v mkarchiso >/dev/null 2>&1; then
    mkarchiso -h >/dev/null
else
    echo "注意：未安装 archiso，已跳过实际 ISO 构建工具检查。"
fi

echo "Villode OS source checks passed."
