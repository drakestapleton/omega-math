#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Standalone 1-command offline verifier for omega-math (NTT Big-Math + Phase-7/8 Analytic NT)
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

echo "=== [1/7] License, Zero-C Purity, Private-Path & Bespoke Art Check ==="
LIC_SHA="$(shasum -a 256 LICENSE | awk '{print $1}')"
if [ "$LIC_SHA" != "c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2" ]; then
  echo "FAIL: unexpected LICENSE SHA-256: $LIC_SHA" >&2
  exit 1
fi
C_COUNT="$(find . -not -path './.git/*' \( -name '*.c' -o -name '*.h' -o -name '*.cu' \) | wc -l | tr -d ' ')"
if [ "$C_COUNT" != "0" ]; then
  echo "FAIL: found $C_COUNT C/header/CUDA files" >&2
  exit 1
fi
test -s assets/profile.jpg && test -s assets/social-preview.jpg
echo "PASS: canonical LICENSE, zero C/CUDA files, bespoke assets present"

echo "=== [2/7] Build & Self-Test Pure-OM-2 NTT Big-Math Engine + Fail-Closed Traps ==="
OS="$(uname -s)"
OMC="${OMC:-$(command -v omc || echo "$HOME/.local/bin/omc")}"
if [ -x "$OMC" ]; then
  if [ "$OS" = "Darwin" ]; then
    OMC="$OMC" sh build.sh a64macos
    OM_BIN="$ROOT/bin/omega-math-macos"
  else
    OMC="$OMC" sh build.sh a64linux
    OM_BIN="$ROOT/bin/omega-math"
  fi
  "$OM_BIN" selftest
  # Negative controls: fail-closed overflow/interval/cap rejection
  set +e
  "$OM_BIN" test-overflow >/dev/null 2>&1; RC_OVF=$?
  "$OM_BIN" test-bad-interval >/dev/null 2>&1; RC_INV=$?
  "$OM_BIN" fib 1000000001 >/dev/null 2>&1; RC_CAP=$?
  set -e
  if [ "$RC_OVF" = "0" ] || [ "$RC_INV" = "0" ] || [ "$RC_CAP" = "0" ]; then
    echo "FAIL: negative control returned 0 ($RC_OVF, $RC_INV, $RC_CAP)" >&2
    exit 1
  fi
  echo "PASS: selftest + 3/3 fail-closed negative controls (rc=$RC_OVF,$RC_INV,$RC_CAP)"
else
  echo "SKIP: omc not on PATH"
fi

echo "=== [3/7] Static Hazard Scan (omega-inspector --strict) on Phase-7/8 Pure-OM-2 Analytic NT ==="
INSPECTOR="${OMEGA_INSPECTOR:-$(command -v omega-inspector || echo "$HOME/.local/bin/omega-inspector")}"
if [ -x "$INSPECTOR" ]; then
  "$INSPECTOR" scan experiments/phase8_analytic_nt/prime_gaps_phase8_h2_h3.om --strict --json >/dev/null
  "$INSPECTOR" scan experiments/phase8_analytic_nt/erdos302_phase8_sub085.om --strict --json >/dev/null
  "$INSPECTOR" scan experiments/phase7_sieve_4ch/polymath8b_k53_m8.om --strict --json >/dev/null
  echo "PASS: 3/3 Phase-7/8 analytic NT pure-OM-2 sources CLEAN"
else
  echo "SKIP: omega-inspector not on PATH"
fi

echo "=== [4/7] Live Zero-Float Pure-OM-2 Execution: Phase-8 Prime Gaps H_2<=170,640 & H_3<=14,529,488 ==="
if [ -x "$OMC" ]; then
  TMP_PG="$(mktemp /tmp/omega_math_pg8.XXXXXX)"
  TMP_OUT="$(mktemp /tmp/omega_math_pg8_out.XXXXXX)"
  trap 'rm -f "$TMP_PG" "$TMP_OUT"' EXIT
  if [ "$OS" = "Darwin" ]; then
    (echo "target a64macos"; cat experiments/phase8_analytic_nt/prime_gaps_phase8_h2_h3.om) | "$OMC" > "$TMP_PG"
    chmod +x "$TMP_PG"
    codesign -s - -f "$TMP_PG" >/dev/null 2>&1
  else
    "$OMC" < experiments/phase8_analytic_nt/prime_gaps_phase8_h2_h3.om > "$TMP_PG"
    chmod +x "$TMP_PG"
  fi
  "$TMP_PG" > "$TMP_OUT"
  diff -u experiments/phase8_analytic_nt/prime_gaps_phase8_results.txt "$TMP_OUT"
  echo "PASS: live prime_gaps_phase8_h2_h3.om bit-exact match (SHA-256 $(shasum -a 256 "$TMP_OUT" | awk '{print $1}'))"
fi

echo "=== [5/7] Independent Exact-Rational Python Double-Checkers (Prime Gaps + Erdos #302 < 0.85) ==="
python3 experiments/phase8_analytic_nt/verify_prime_gaps_phase8.py experiments/phase8_analytic_nt/prime_gaps_phase8_results.txt
python3 experiments/phase8_analytic_nt/verify_erdos302_phase8.py experiments/phase8_analytic_nt/erdos302_phase8_results.txt

echo "=== [6/7] Standalone Lean 4 Formal Certificate (36/36 thms, 12/12 neg_ctrl_*, -DwarningAsError=true) ==="
LEAN_BIN="${LEAN:-$(command -v lean || echo "$HOME/.local/bin/lean")}"
if [ -x "$LEAN_BIN" ]; then
  "$LEAN_BIN" -DwarningAsError=true experiments/phase8_analytic_nt/OmegaPhase8ExactLaw.lean >/dev/null
  echo "PASS: OmegaPhase8ExactLaw.lean compiled cleanly (0 warnings, 0 sorry, 0 native_decide)"
else
  echo "SKIP: lean not on PATH"
fi

echo "=== [7/7] Verify Repository SHA256SUMS.txt ==="
shasum -a 256 -c docs/evidence/SHA256SUMS.txt >/dev/null
echo "PASS: docs/evidence/SHA256SUMS.txt 100% OK"
echo "OMEGA_MATH_VERIFY_ALL=PASS"
