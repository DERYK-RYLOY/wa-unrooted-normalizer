#!/usr/bin/env bash
# Build the flashable Magisk zip for WhatsApp Unrooted Normalizer.
# Usage: bash scripts/build.sh [version]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODDIR="$ROOT/module"
DIST="$ROOT/dist"

VERSION="${1:-$(sed -n 's/^version=//p' "$MODDIR/module.prop" | head -n1 | sed 's/ .*//')}"
VERSION="${VERSION#v}"
NAME="WA-Unrooted-Normalizer-v${VERSION}.zip"
OUT="$DIST/$NAME"

if [ ! -f "$MODDIR/module.prop" ]; then
  echo "error: module/module.prop not found" >&2
  exit 1
fi
if [ ! -f "$MODDIR/META-INF/com/google/android/update-binary" ]; then
  echo "error: META-INF update-binary missing" >&2
  exit 1
fi

mkdir -p "$DIST"
rm -f "$OUT"

if command -v zip >/dev/null 2>&1; then
  (cd "$MODDIR" && zip -r -9 -q "$OUT" . -x '.*' -x '*/.*')
else
  # Fallback using python if zip is unavailable
  python3 - "$MODDIR" "$OUT" <<'PY'
import os, sys, zipfile
src, out = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for root, dirs, files in os.walk(src):
        dirs.sort()
        for f in sorted(files):
            if f.startswith("."):
                continue
            full = os.path.join(root, f)
            rel = os.path.relpath(full, src).replace(os.sep, "/")
            z.write(full, rel)
PY
fi

# Verify layout: module.prop and META-INF must be at zip root
if command -v unzip >/dev/null 2>&1; then
  unzip -l "$OUT" | grep -q ' module.prop$' || { echo "error: module.prop not at zip root" >&2; exit 1; }
fi

SHA="$(sha256sum "$OUT" | awk '{print $1}')"
SIZE="$(wc -c < "$OUT" | tr -d ' ')"
echo "Built:  $OUT"
echo "Size:   $SIZE bytes"
echo "SHA256: $SHA"
