# Architecture

## Overview

ArchLume OS is built as an `archiso` profile that produces a bootable install ISO. The ISO boots into a minimal X11 graphical session and autostarts Calamares for installation to disk. There is no "try live" mode by default.

## Components (Stage 1)

| Layer | Choice | Reason |
|---|---|---|
| Base | Arch Linux (`base`, `linux`, firmware) | Rolling, minimal, well-documented |
| Image builder | `archiso` | Official Arch ISO build tool |
| ISO boot | syslinux (BIOS) + GRUB (UEFI) | archiso-supported modes covering both firmware types |
| Installed system boot | GRUB (UEFI + BIOS) | Single bootloader for installed system |
| Display server | Xorg | Required for X11-only apps/workflows (e.g. OBS) |
| Window manager | Openbox | Lightweight, floating, highly customizable |
| Terminal | Alacritty | Fast, modern, single preinstalled user app |
| Installer | Calamares | Proven graphical installer, configurable |
| Network | NetworkManager | Simple reliable networking for install/target system |
| Screenshots | `scrot` or `maim` (TBD finalize) | Small CLI screenshot tool, bindable to hotkeys |
| Filesystem (default) | btrfs | Default installer option; simple subvolume layout planned |

## Graphical Session (planned)

- Login: lightweight autologin on install ISO (no heavy DM unless needed); installed system uses a minimal login path (to be finalized).
- Openbox provides window controls (move/resize/minimize/close), keybindings, and menu.
- Alacritty is available as a normal window.
- Calamares autostarts on ISO boot.
- A minimal panel/bar may be added only if needed for usability (must remain lightweight).

## Installer Flow (planned)

1. Install ISO boots to minimal X session.
2. Calamares autostarts (ArchLume installer).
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
