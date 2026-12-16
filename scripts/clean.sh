#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "Cleaning build artifacts (work/, .repo cache kept by default)..."
rm -rf work/x86_64 work/iso work/lock work/profile-copy
echo "Done. dist/ and .repo/ preserved."
