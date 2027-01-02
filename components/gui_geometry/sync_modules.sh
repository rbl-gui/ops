#!/usr/bin/env bash
# Regenerate the vendored module mirror from the canonical src implementation,
# or verify with --check that the mirror has not drifted.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT/src/gui_geometry.rbl"
MIRROR="$ROOT/modules/gui_geometry.rbl"

if [ ! -f "$SRC" ]; then
  echo "missing canonical source: $SRC" >&2
  exit 2
fi

if [ "${1:-}" = "--check" ]; then
  if [ ! -f "$MIRROR" ]; then
    echo "[FAIL] missing generated module mirror: $MIRROR" >&2
    exit 3
  fi
  if ! cmp -s "$SRC" "$MIRROR"; then
    echo "[FAIL] module mirror drift: run components/gui_geometry/sync_modules.sh" >&2
    exit 4
  fi
  echo "[PASS] module mirror matches src/gui_geometry.rbl"
  exit 0
fi

mkdir -p "$ROOT/modules"
cp "$SRC" "$MIRROR"
cmp -s "$SRC" "$MIRROR"
echo "[PASS] regenerated modules/gui_geometry.rbl from src/gui_geometry.rbl"
