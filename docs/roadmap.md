# Roadmap

## Stage 0 — Foundation (current)

- [x] Audit dev environment and confirm key requirements
- [x] Create `AGENTS.md`
- [x] Create base docs and repository structure
- [ ] Add initial `archiso` profile skeleton
- [ ] Add Dockerized build script
- [ ] Add QEMU test scripts

## Stage 1 — Minimal bootable install ISO

- [ ] Bootable install ISO (UEFI + BIOS)
- [ ] Minimal Xorg + Openbox session on ISO
- [ ] Calamares autostarts on boot
- [ ] Alacritty preinstalled
- [ ] Working keyboard/mouse/hotkeys
- [ ] Screenshot command/hotkey works
- [ ] NetworkManager works in install environment
- [ ] Calamares installs to virtual disk
- [ ] Installed system boots from virtual disk (UEFI + BIOS)

## Stage 2 — Stabilization

- [ ] Reproducible builds documented
- [ ] Basic smoke-test checklist/script
- [ ] Fix installer/runtime bugs found in QEMU
- [ ] Refine package list (remove unnecessary deps)
- [ ] First verified GitHub release (only after tests pass)

## Stage 3 — ArchLume identity (later)

- [ ] Custom branding (boot, installer, session)
- [ ] Default Openbox theme/keybindings/menu
- [ ] Custom helper tools (only where justified)
- [ ] Update/maintenance workflow

## Out of Scope for Now

- Full custom desktop environment
- App store / large software catalog
- Preinstalled end-user apps
- Unsupported "kitchen sink" customization
