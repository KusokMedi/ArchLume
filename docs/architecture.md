# Architecture

## Overview

ArchLume OS is built as an `archiso` profile that produces a bootable live ISO. The live system boots into a minimal X11 graphical session and provides Calamares for installation to disk.

## Components (Stage 1)

| Layer | Choice | Reason |
|---|---|---|
| Base | Arch Linux (`base`, `linux`, firmware) | Rolling, minimal, well-documented |
| Image builder | `archiso` | Official Arch ISO build tool |
| Boot | GRUB (UEFI + BIOS) | Single bootloader for both firmware modes |
| Display server | Xorg | Required for X11-only apps/workflows (e.g. OBS) |
| Window manager | Openbox | Lightweight, floating, highly customizable |
| Terminal | Alacritty | Fast, modern, single preinstalled user app |
| Installer | Calamares | Proven graphical installer, configurable |
| Network | NetworkManager | Simple reliable networking for live/install/target |
| Screenshots | `scrot` or `maim` (TBD finalize) | Small CLI screenshot tool, bindable to hotkeys |
| Filesystem (default) | btrfs | Default installer option; simple subvolume layout planned |

## Graphical Session (planned)

- Display manager / login: lightweight autologin for live ISO (no heavy DM unless needed); installed system uses a minimal login path (to be finalized).
- Openbox provides window controls (move/resize/minimize/close), keybindings, and menu.
- Alacritty is available as a normal window.
- A minimal panel/bar may be added only if needed for usability (must remain lightweight).

## Installer Flow (planned)

1. Live ISO boots to minimal X session.
2. User launches ArchLume installer (Calamares).
3. Calamares handles locale/keyboard/user/partitioning/bootloader.
4. Partitioning/formatting requires explicit confirmation (Calamares default behavior + our config).
5. System installs minimal package set and boots independently.

## Build Environment

The development host is Debian 13, so `archiso` is executed inside an Arch Linux Docker container. QEMU runs on the host for boot/install tests.

## Open Decisions

- Final screenshot tool (`scrot` vs `maim`).
- Whether a minimal panel (e.g. `tint2`) is needed in stage 1.
- Exact autologin/login mechanism for live and installed system.
- Calamares branding/style details.
- License.
