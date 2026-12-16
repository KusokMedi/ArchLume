#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

IMAGE_NAME="${ARCHLUME_BUILDER_IMAGE:-archlinux:latest}"
WORK_DIR="$ROOT_DIR/work"
OUT_DIR="$ROOT_DIR/dist"
REPO_DIR="$ROOT_DIR/.repo"

mkdir -p "$WORK_DIR" "$OUT_DIR" "$REPO_DIR"

DOCKER=(docker)
if ! docker info >/dev/null 2>&1; then
  if sudo -n docker info >/dev/null 2>&1; then
    DOCKER=(sudo docker)
  else
    echo "error: docker is not accessible (try running as a user in docker group or with sudo)" >&2
    exit 1
  fi
fi

echo "==> Building ArchLume ISO using $IMAGE_NAME"
echo "==> Work: $WORK_DIR"
echo "==> Out:  $OUT_DIR"

exec "${DOCKER[@]}" run --rm --privileged \
  --name archlume-build \
  --memory="${ARCHLUME_DOCKER_MEMORY:-3g}" \
  --memory-swap="${ARCHLUME_DOCKER_SWAP:-4g}" \
  -e ARCHLUME_MIRROR="${ARCHLUME_MIRROR:-https://geo.mirror.pkgbuild.com}" \
  -v "$ROOT_DIR:/build:rw" \
  -v "$WORK_DIR:/build/work:rw" \
  -v "$OUT_DIR:/build/out:rw" \
  -v "$REPO_DIR:/opt/archlume-repo:rw" \
  "$IMAGE_NAME" \
  bash /build/scripts/build-in-container.sh
