#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Build omega-math from pure seeded Omega (OM-2) on Linux AArch64 (Spark) or macOS ARM64.
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
mkdir -p "$ROOT/build" "$ROOT/bin"

UNITS="
$ROOT/src/00_io_sha256.om
$ROOT/src/10_ntt_bigint.om
$ROOT/src/20_fib_pi_euler.om
$ROOT/src/30_yang_mills.om
$ROOT/src/40_main.om
"

OS="$(uname -s)"
TARGET="${1:-auto}"
if [ "$TARGET" = "auto" ]; then
    if [ "$OS" = "Darwin" ]; then
        TARGET="a64macos"
    else
        TARGET="a64linux"
    fi
fi

SRC_COMBINED="$ROOT/build/omega_math_${TARGET}.om"
: > "$SRC_COMBINED"
if [ "$TARGET" = "a64macos" ]; then
    printf 'target a64macos\n' >> "$SRC_COMBINED"
fi
for u in $UNITS; do
    cat "$u" >> "$SRC_COMBINED"
done

if [ "$TARGET" = "a64macos" ]; then
    OMC="${OMC:-$HOME/.local/bin/omc}"
    OUT="$ROOT/bin/omega-math-macos"
else
    OMC="${OMC:-$HOME/canon/omega-mv/seed/out/omc}"
    OUT="$ROOT/bin/omega-math"
fi

if [ ! -x "$OMC" ]; then
    echo "ERROR: omc compiler not found or not executable: $OMC" >&2
    exit 1
fi

TMP_OUT="${OUT}.tmp"
"$OMC" < "$SRC_COMBINED" > "$TMP_OUT"
chmod +x "$TMP_OUT"
if [ "$TARGET" = "a64macos" ]; then
    codesign -s - -f "$TMP_OUT" >/dev/null 2>&1
fi
mv -f "$TMP_OUT" "$OUT"

BYTES="$(wc -c < "$OUT" | tr -d ' ')"
echo "BUILT target=$TARGET bin=$OUT bytes=$BYTES omc=$OMC"
if [ "$TARGET" = "a64linux" ] && [ "$BYTES" -ge 65536 ]; then
    echo "ERROR: static ELF size $BYTES >= 65536 bytes (64 KiB cap exceeded)" >&2
    exit 1
fi
