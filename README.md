# ArchLume OS

**ArchLume OS** is a custom Linux distribution based on Arch Linux. The project aims to build a minimal, fast, and extensible foundation that can gradually evolve into a fully custom desktop environment.

> Status: **early development (Stage 0 — foundation)**. There is no installable ISO release yet.

## Goals

- Arch Linux as the base
- Minimal resource usage
- No unnecessary preinstalled applications
- Clean, understandable architecture
- A minimal graphical X11 session as the foundation for a custom desktop environment
- Reproducible ISO builds and QEMU-based testing

## Stage 1 (current target)

The first milestone is a bootable install ISO (no live "try" mode) with:

- Xorg + Openbox (minimal custom graphical session)
- Alacritty as the only preinstalled user application
- Basic system utilities (networking, screenshots, input/hotkeys, package management)
- Calamares graphical installer
- UEFI + Legacy BIOS boot (GRUB)
- `btrfs` as the default filesystem option in the installer

Not included: full desktop environments (XFCE/GNOME/KDE), browsers, Discord, OBS, or other end-user apps.

## Repository Layout

- `profile/` — `archiso` profile (install ISO system configuration)
- `scripts/` — build and QEMU test scripts
- `docs/` — architecture, roadmap, build/test notes
- `dist/` — built ISO images (gitignored)

See [`AGENTS.md`](AGENTS.md) for development rules and confirmed decisions.

## Documentation

- [Architecture](docs/architecture.md)
- [Roadmap](docs/roadmap.md)
- [Build & Test](docs/build-and-test.md)
- [Русская версия README](README_RU.md)

## Build (planned)

The ISO is built with `archiso` inside an Arch Linux Docker container (development host is Debian). Test runs use QEMU with virtual disks only.

```bash
./scripts/build.sh
./scripts/test-qemu-bios.sh dist/<image>.iso
./scripts/test-qemu-uefi.sh dist/<image>.iso
```

> The build/test scripts are being implemented. Do not treat an untested image as a release.

## Safety

- Installer disk operations must require explicit confirmation.
- Development/testing uses virtual disks only.
- No secrets, tokens, or private keys are committed.

## License

TBD.
