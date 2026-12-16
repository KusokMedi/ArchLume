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

OVMF_CODE="${OVMF_CODE:-/usr/share/OVMF/OVMF_CODE_4M.fd}"
OVMF_VARS_SRC="${OVMF_VARS_SRC:-/usr/share/OVMF/OVMF_VARS_4M.fd}"
if [[ ! -f "$OVMF_CODE" ]]; then
  # Debian/other common paths fallback
  for p in /usr/share/OVMF/OVMF_CODE.fd /usr/share/edk2/ovmf/OVMF_CODE.fd; do
    [[ -f "$p" ]] && OVMF_CODE="$p" && break
  done
fi
if [[ ! -f "$OVMF_VARS_SRC" ]]; then
  for p in /usr/share/OVMF/OVMF_VARS.fd /usr/share/edk2/ovmf/OVMF_VARS.fd; do
    [[ -f "$p" ]] && OVMF_VARS_SRC="$p" && break
  done
fi
if [[ ! -f "$OVMF_CODE" || ! -f "$OVMF_VARS_SRC" ]]; then
  echo "error: OVMF firmware not found. Install ovmf (Debian: sudo apt install ovmf)." >&2
  exit 1
fi

DISK="${2:-work/qemu-uefi.qcow2}"
VARS="${3:-work/OVMF_VARS_archlume.fd}"
mkdir -p "$(dirname "$DISK")"
if [[ ! -f "$DISK" ]]; then
  qemu-img create -f qcow2 "$DISK" 20G
fi
if [[ ! -f "$VARS" ]]; then
  cp "$OVMF_VARS_SRC" "$VARS"
fi

exec qemu-system-x86_64 \
  -enable-kvm \
  -m 3072 \
  -smp 2 \
  -cpu host \
  -drive if=pflash,format=raw,readonly=on,file="$OVMF_CODE" \
  -drive if=pflash,format=raw,file="$VARS" \
  -drive file="$DISK",format=qcow2,if=virtio \
  -cdrom "$ISO" \
  -boot d \
  -vga virtio \
  -display gtk \
  -device virtio-net-pci,netdev=net0 \
  -netdev user,id=net0 \
  -name "ArchLume UEFI"
