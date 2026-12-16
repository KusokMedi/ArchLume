# Build & Test

## Status

Build and test scripts are not implemented yet. This document defines the intended workflow.

## Host Requirements

Development host (current): Debian 13.

Required tools:

- `docker` (for running `archiso` build in an Arch container)
- `qemu-system-x86_64`
- `qemu-img`
- OVMF firmware (for UEFI tests)

QEMU/OVMF can be installed on Debian host when needed:

```bash
sudo apt install qemu-system-x86 qemu-utils ovmf
```

## Build ISO (planned)

```bash
./scripts/build.sh
```

Expected behavior:

- Runs `mkarchiso` inside an Arch Linux Docker container.
- Uses `profile/` as source.
- Writes temporary build files to `work/` (gitignored).
- Writes final ISO to `dist/` (gitignored).
- Produced ISO is an install image (no live "try" mode) and autostarts Calamares.

## Test in QEMU (planned)

BIOS:

```bash
./scripts/test-qemu-bios.sh dist/<image>.iso
```

UEFI:

```bash
./scripts/test-qemu-uefi.sh dist/<image>.iso
```

## Installer Test (planned)

- Create a virtual disk image (`qemu-img create -f qcow2 ...`).
- Boot ISO in QEMU with that virtual disk attached.
- Run Calamares and install.
- Reboot QEMU from the virtual disk (without ISO) and verify boot/login/network.

All disk operations must target virtual disk images only.

## Safety Notes

- Never pass real host disks to QEMU.
- Do not publish ISO artifacts until boot + install tests pass.
- Keep build memory usage reasonable on 4 GB RAM hosts.
