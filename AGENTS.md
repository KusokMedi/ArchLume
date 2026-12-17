# ArchLume OS — Agent Instructions

This document is the main development guide for ArchLume OS. Keep it accurate and update it when architecture, decisions, or workflow change.

## Project Purpose

ArchLume OS is a custom Linux distribution based on Arch Linux. The project is long-term and should grow gradually from a clean, minimal, and extensible foundation.

The goal is **not** to build a "ready-made Arch spin" with many apps. The goal is to build a controlled base system that can later evolve into a custom desktop environment.

## Core Principles

- Arch Linux as the base.
- Minimal resource usage (target hardware can be modest).
- No unnecessary software, services, or background daemons.
- Full control over installed packages.
- Clean and understandable architecture.
- A minimal graphical foundation that can evolve into a custom desktop environment.
- Convenient development, reproducible builds, and testable releases.

## Confirmed Decisions (v0 foundation)

- **Target architecture:** `x86_64`.
- **Image build system:** `archiso` (built inside an Arch Linux Docker container on the Debian dev host; ISO tests run in QEMU on the host).
- **Boot support:** UEFI + Legacy BIOS.
- **Bootloader (installed system):** GRUB for both UEFI and BIOS.
- **Bootloader (ISO image):** `syslinux` for BIOS + GRUB for UEFI (archiso bootmode constraint). The installed system still uses GRUB for both.
- **Default filesystem (installer default):** `btrfs` with subvolumes `@` and `@home` (Calamares layout).
- **Graphical base (stage 1):** custom minimal X session, not a full DE.
  - Display server: Xorg.
  - Window manager: Openbox.
  - Terminal (only preinstalled user app): Alacritty.
  - Session goal: movable/resizable/minimizable windows, multiple apps, proper X11 compatibility (including screen recording apps such as OBS installed later by the user).
- **Installer:** Calamares (graphical), running on top of the minimal X session. No full desktop environment added just for the installer.
- **ISO mode:** **no live "try" mode** by default. Install ISO boots into a minimal graphical session and autostarts Calamares. (Separate live ISO may be considered later only if explicitly requested.)
- **Installed system login:** LightDM (lightweight DM) into Openbox session.
- **Audio (installed system):** PipeWire + WirePlumber + pipewire-pulse + pipewire-alsa.
- **File manager:** PCManFM (lightweight GUI).
- **Out-of-box hardware support goal:** Wi-Fi, Bluetooth, audio, common laptop/PC hardware should work after install (NetworkManager, BlueZ, firmware, microcode, sensible defaults).
- **Visual direction:** dark minimalist (ArchLume branding/theme), consistent across Openbox/tint2/LightDM/GTK.
- **Docs/commits language:** English (primary) + `README_RU.md`.
- **License:** TBD (confirm before first public release if needed).

## Non-Goals (Stage 1)

Do not include:

- Full XFCE / GNOME / KDE Plasma or other heavy desktop environments.
- Discord, OBS, media apps, office apps, games.
- Large sets of preinstalled user applications.
- Unnecessary background services.

Do include what is required for a working base system:

- Keyboard/mouse/input handling.
- Window management and basic hotkeys.
- Screenshot capability.
- Networking and package installation (`pacman`).
- Basic system utilities needed to avoid "command not found" for expected base actions.

## Explicit Exceptions (user-confirmed)

- **Chromium** — preinstalled (browser). User requested despite the general "no browsers" rule.
- **yay** — preinstalled AUR helper. User requested. (Built from AUR during image build.)

## Repository Structure

```
.
├── AGENTS.md                 # This file (source of truth for project rules/decisions)
├── README.md                 # Project overview (English)
├── README_RU.md              # Project overview (Russian)
├── LICENSE                   # License (TBD)
├── .gitignore
├── docs/
│   ├── architecture.md       # System architecture and component choices
│   ├── roadmap.md            # Milestones and next steps
│   └── build-and-test.md     # How to build ISO and test in QEMU
├── profile/                  # archiso profile
│   ├── profiledef.sh
│   ├── packages.x86_64
│   ├── pacman.conf
│   ├── airootfs/             # Files copied into the ISO system filesystem
│   ├── grub/                 # GRUB config for ISO boot (UEFI)
│   ├── efiboot/              # UEFI boot entries (archiso grub mode)
│   └── syslinux/             # BIOS boot config (archiso syslinux mode)
├── scripts/
│   ├── build.sh              # Build ISO (Dockerized archiso)
│   ├── test-qemu-bios.sh     # Boot ISO in QEMU (BIOS)
│   ├── test-qemu-uefi.sh     # Boot ISO in QEMU (UEFI)
│   └── clean.sh              # Clean build artifacts (safe)
└── dist/                     # Built ISO images (gitignored)
```

## Technology Stack

- **Base:** Arch Linux packages (`base`, `linux`, firmware as needed).
- **Build:** `archiso` profile in `profile/`.
- **Installer:** Calamares + ArchLume branding/config modules.
- **Graphics:** Xorg, Openbox, Alacritty.
- **Networking:** NetworkManager (minimal, no heavy extras).
- **Testing:** QEMU (`qemu-system-x86_64`, OVMF for UEFI).

## Development Rules

- Work only inside this project directory.
- Do not create a nested `ArchLume/` project folder.
- Do not delete or overwrite existing files without need.
- Prefer small, reversible changes; document important decisions here.
- Keep configuration minimal and explain non-obvious choices in docs/comments.
- Do not add packages "just in case"; every package must have a reason.

## Git & GitHub Rules

- Use Git for all changes.
- Commit messages: Conventional Commits (`chore:`, `feat:`, `build:`, `fix:`, `docs:`, `test:`, `refactor:`).
- Do not mix unrelated changes in one giant commit.
- Do not commit secrets, private keys, tokens, passwords, or sensitive configs.
- Do not force-push/rewrite remote history without explicit user confirmation.
- Do not publish releases with untested ISOs.
- Before risky/destructive git operations, ask the user.

Repository: `https://github.com/KusokMedi/ArchLume` (public, `origin` configured).

## Build & Test Process (planned/working target)

1. Edit profile/config/scripts.
2. Build ISO: `./scripts/build.sh` (uses Dockerized `archiso`; outputs to `dist/`).
3. Boot ISO in QEMU (BIOS): `./scripts/test-qemu-bios.sh dist/<image>.iso`.
4. Boot ISO in QEMU (UEFI): `./scripts/test-qemu-uefi.sh dist/<image>.iso`.
5. Test installer on a virtual disk only.
6. Boot installed system from the virtual disk and verify.

Build artifacts go to `work/` (temporary, gitignored) and `dist/` (gitignored). Source stays in `profile/` and `scripts/`.

## Safety Rules

- Never format physical disks.
- Never use real server disks for installer tests.
- Never delete user data.
- Disk partitioning/formatting actions in installer must require explicit user confirmation.
- Do not disable host system services to speed up builds.
- Do not run dangerous commands without checking consequences.
- Do not declare a build successful if tests failed.

## Current Stage

**Stage 0 — Foundation (in progress).**

- Repository exists and is connected to GitHub.
- Project instructions and structure are being created.
- No working ISO/profile yet.

## Known Issues / Constraints

- Dev host is Debian 13 (not Arch): native `mkarchiso` unavailable; ISO builds must run in an Arch Docker container.
- Host has 4 GB RAM and HDD: builds/tests must be memory-conscious; avoid parallel heavy tasks.
- QEMU/OVMF may need to be installed on host before tests.
- Calamares packaging/config for ArchLume needs careful integration (Arch package availability in ISO repo/profile).

## Next Tasks

- [x] Create base project docs (`README.md`, `README_RU.md`, `docs/*`).
- [x] Add `.gitignore` and license decision placeholder.
- [x] Create initial `archiso` profile skeleton (UEFI+BIOS boot modes).
- [x] Define package set (Xorg, Openbox, Alacritty, NetworkManager, Calamares, screenshot tool, chromium, yay).
- [x] Add Dockerized build script (with AUR package build for Calamares/yay) and QEMU test scripts.
- [x] Build first bootable ISO.
- [ ] Smoke-test ISO boot in QEMU (BIOS + UEFI) to graphical Calamares.
- [ ] Configure/verify Calamares install to virtual disk (UEFI + BIOS), boot installed system.
- [ ] Fix issues, document, tag/release only after verified tests.
