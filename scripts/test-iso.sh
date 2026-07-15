#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
iso="${1:-$(find "$repo_dir/out" -maxdepth 1 -name 'villode-os-*.iso' -print 2>/dev/null | sort | tail -1)}"

[[ -n "$iso" && -f "$iso" ]] || {
    echo "找不到 Villode OS ISO。先运行 scripts/build-iso.sh。" >&2
    exit 66
}

if command -v run_archiso >/dev/null 2>&1; then
    exec run_archiso -u -i "$iso"
fi

command -v qemu-system-x86_64 >/dev/null 2>&1 || {
    echo "缺少 QEMU。请安装 qemu-desktop 和 edk2-ovmf。" >&2
    exit 69
}

exec qemu-system-x86_64 \
    -enable-kvm -m 4096 -smp 4 \
    -device virtio-vga-gl -display gtk,gl=on \
    -device intel-hda -device hda-duplex \
    -nic user,model=virtio-net-pci \
    -cdrom "$iso" -boot d
