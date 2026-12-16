#!/usr/bin/env bash
set -euo pipefail

ISO="${1:-}"
if [[ -z "$ISO" ]]; then
  ISO="$(ls -1t dist/*.iso 2>/dev/null | head -n1 || true)"
fi
if [[ -z "$ISO" || ! -f "$ISO" ]]; then
  echo "Usage: $0 <path-to.iso>" >&2
  echo "No ISO found in dist/." >&2
  exit 1
fi

DISK="${2:-work/qemu-bios.qcow2}"
mkdir -p "$(dirname "$DISK")"
if [[ ! -f "$DISK" ]]; then
  qemu-img create -f qcow2 "$DISK" 20G
fi

exec qemu-system-x86_64 \
  -enable-kvm \
  -m 3072 \
  -smp 2 \
  -cpu host \
  -drive file="$DISK",format=qcow2,if=virtio \
  -cdrom "$ISO" \
  -boot d \
  -vga virtio \
  -display gtk \
  -device virtio-net-pci,netdev=net0 \
  -netdev user,id=net0 \
  -name "ArchLume BIOS"
