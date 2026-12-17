#!/usr/bin/env bash
set -euo pipefail

# Runs inside Arch Linux container (privileged) to build ArchLume ISO.

BUILD_DIR=/build
PROFILE_DIR="$BUILD_DIR/profile"
WORK_DIR="$BUILD_DIR/work"
OUT_DIR="$BUILD_DIR/out"
REPO_DIR=/opt/archlume-repo
PROFILE_WORK="$WORK_DIR/profile-copy"

echo "==> ArchLume container build starting"
echo "==> Mirror: ${ARCHLUME_MIRROR:-default}"

# Faster mirror (optional)
if [[ -n "${ARCHLUME_MIRROR:-}" ]]; then
  cat > /etc/pacman.d/mirrorlist <<EOF
Server = ${ARCHLUME_MIRROR}/\$repo/os/\$arch
EOF
fi

# Make pacman more resilient to slow mirrors
sed -i 's/^#\?ParallelDownloads.*/ParallelDownloads = 3/' /etc/pacman.conf || true
grep -q '^DisableDownloadTimeout' /etc/pacman.conf || sed -i '/^ParallelDownloads/a DisableDownloadTimeout' /etc/pacman.conf || true

pacman -Syy --noconfirm --needed archlinux-keyring
pacman -Syu --noconfirm --needed \
  archiso \
  base-devel \
  git \
  sudo \
  dosfstools \
  e2fsprogs \
  squashfs-tools \
  grub \
  python

# Build user for makepkg (makepkg refuses root)
if ! id builder >/dev/null 2>&1; then
  useradd -m -s /bin/bash builder
fi
echo 'builder ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/builder
chmod 440 /etc/sudoers.d/builder

mkdir -p "$REPO_DIR"
chown -R builder:builder "$REPO_DIR"

build_aur_pkg() {
  local name="$1"
  local pkg_pattern="$2"
  if compgen -G "$REPO_DIR/${pkg_pattern}" >/dev/null; then
    echo "==> AUR package already present: $name"
    return 0
  fi
  echo "==> Building AUR package: $name"
  rm -rf "/tmp/build-$name"
  sudo -u builder git clone --depth 1 "https://aur.archlinux.org/${name}.git" "/tmp/build-$name"
  cd "/tmp/build-$name"
  # makepkg as builder
  sudo -u builder env HOME=/home/builder bash -lc "cd /tmp/build-$name && makepkg -s --noconfirm --needed"
  cp -v ./*.pkg.tar.* "$REPO_DIR/"
  cd "$BUILD_DIR"
}

# Build required AUR packages
build_aur_pkg yay "yay-*.pkg.tar.*"
build_aur_pkg calamares "calamares-*.pkg.tar.*"

# Create/update local repo DB
cd "$REPO_DIR"
repo-add archlume-local.db.tar.gz ./*.pkg.tar.* 2>/dev/null || repo-add archlume-local.db.tar.gz ./*.pkg.tar.zst
cd "$BUILD_DIR"

# Clean previous mkarchiso state (keep only the fresh profile copy)
mkdir -p "$WORK_DIR"
find "$WORK_DIR" -mindepth 1 -maxdepth 1 -not -name 'profile-copy' -exec rm -rf {} +

# Prepare a profile copy so we don't mutate source during build
rm -rf "$PROFILE_WORK"
cp -r "$PROFILE_DIR" "$PROFILE_WORK"

# Ensure local repo is present in profile pacman.conf (idempotent)
if ! grep -q "\[archlume-local\]" "$PROFILE_WORK/pacman.conf"; then
  cat >> "$PROFILE_WORK/pacman.conf" <<'CONF'

[archlume-local]
SigLevel = Optional TrustAll
Server = file:///opt/archlume-repo
CONF
fi

echo "==> Running mkarchiso"
attempt=1
max_attempts=3
until mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE_WORK"; do
  if [[ $attempt -ge $max_attempts ]]; then
    echo "==> mkarchiso failed after $attempt attempts" >&2
    exit 1
  fi
  echo "==> mkarchiso failed (attempt $attempt/$max_attempts), cleaning work state and retrying..."
  find "$WORK_DIR" -mindepth 1 -maxdepth 1 -not -name 'profile-copy' -exec rm -rf {} +
  attempt=$((attempt+1))
  sleep 10
done

echo "==> Build finished. ISO(s) in /build/out:"
ls -lh "$OUT_DIR"/*.iso 2>/dev/null || true
