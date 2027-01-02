#!/usr/bin/env bash
set -euo pipefail

TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
CACHE_SUBSTITUTERS="https://cache.nixos.org"
CACHE_TRUSTED_PUBLIC_KEYS="cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="

echo "[1/3] Static configuration checks"
nix-build "$TEST_DIR" -A staticCheck

echo "[2/3] XanMod kernel and toplevel build"
nix-build "$TEST_DIR" -A buildTest \
  --option substituters "$CACHE_SUBSTITUTERS" \
  --option trusted-public-keys "$CACHE_TRUSTED_PUBLIC_KEYS"

echo "[3/3] XanMod VM boot test"
nix-build "$TEST_DIR" -A vmTest \
  --option substituters "$CACHE_SUBSTITUTERS" \
  --option trusted-public-keys "$CACHE_TRUSTED_PUBLIC_KEYS"

echo "All XanMod tests passed."
