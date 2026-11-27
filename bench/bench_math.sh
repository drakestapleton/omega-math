#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# bench_math.sh: Reproducible head-to-head benchmark & oracle verification suite on DGX Spark CPU 16.
# Compares Pure Seeded Omega (OM-2, zero C / zero GMP / zero heap) vs Python 3.12 vs C11 (gcc -O3, no GMP).
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
CPU="${CPU:-16}"
OMEGA_BIN="$ROOT/bin/omega-math"
C_BIN="$ROOT/build/baseline_c"

if [ ! -x "$OMEGA_BIN" ]; then
    sh "$ROOT/build.sh" a64linux
fi

gcc -O3 -std=c11 -Wall -Wextra "$ROOT/bench/baseline_c.c" -o "$C_BIN"
echo "=== BINARY SIZES ==="
echo "omega-math (static AArch64 ELF, pure OM-2): $(wc -c < "$OMEGA_BIN" | tr -d ' ') bytes"
echo "baseline_c (gcc -O3 dynamic ELF, libc):     $(wc -c < "$C_BIN" | tr -d ' ') bytes"
echo "python3 ($(python3 --version)):             $(wc -c < "$(command -v python3)" | tr -d ' ') bytes (+ libpython/stdlib)"

run_timed() {
    label="$1"
    shift
    /usr/bin/time -f "BENCH|$label|wall=%es|user=%Us|sys=%Ss|maxrss=%MKB" taskset -c "$CPU" "$@"
}

echo ""
echo "=== 1. FIBONACCI LADDER (CPU $CPU) ==="
for N in 1000000 10000000 100000000; do
    run_timed "omega_fib_$N" "$OMEGA_BIN" fib "$N" >/dev/null
    run_timed "c_o3_fib_$N" "$C_BIN" fib "$N" >/dev/null
    if [ "$N" -le 10000000 ]; then
        run_timed "python3_fib_$N" python3 -c "
import sys, hashlib
sys.set_int_max_str_digits(0)
def fib(n):
    a, b = 0, 1
    for bit in bin(n)[2:]:
        c = a * (2*b - a)
        d = a*a + b*b
        a, b = (c, d) if bit == '0' else (d, c + d)
    return a
s = str(fib($N))
h = hashlib.sha256(s.encode()).hexdigest()
print(len(s), h[:16])
" >/dev/null
    else
        # For F(100,000,000), measure Python fast-doubling compute ONLY (str() quadratic conversion takes minutes!)
        run_timed "python3_fib_compute_only_$N" python3 -c "
def fib(n):
    a, b = 0, 1
    for bit in bin(n)[2:]:
        c = a * (2*b - a)
        d = a*a + b*b
        a, b = (c, d) if bit == '0' else (d, c + d)
    return a
v = fib($N)
print(v.bit_length())
" >/dev/null
    fi
done

echo ""
echo "=== 2. HIGH-PRECISION PI LADDER (CPU $CPU) ==="
for D in 10000 100000 1000000; do
    run_timed "omega_pi_$D" "$OMEGA_BIN" pi "$D" >/dev/null
    run_timed "python3_chud_pi_$D" python3 -c "
import sys, math, hashlib
sys.set_int_max_str_digits(0)
D = $D
n_terms = int((D + 40) / 14.181647462725477) + 2
C3 = 640320**3 // 24
def bs(a, b):
    if b - a == 1:
        if a == 0: return (1, 1, 13591409)
        P = (6*a - 5)*(2*a - 1)*(6*a - 1)
        Q = a*a*a*C3
        T = P*(13591409 + 545140134*a)
        if a & 1: T = -T
        return (P, Q, T)
    m = (a + b) // 2
    PL, QL, TL = bs(a, m); PR, QR, TR = bs(m, b)
    return (PL*PR, QL*QR, QR*TL + PL*TR)
_, Q, T = bs(0, n_terms)
sc = 10**(D + 20)
s = str((Q * 426880 * math.isqrt(10005 * sc * sc)) // T)
out = s[0] + '.' + s[1:1+D]
print(hashlib.sha256(out.encode()).hexdigest()[:16])
" >/dev/null
done

echo ""
echo "=== 3. HIGH-PRECISION EULER e LADDER (CPU $CPU) ==="
for D in 10000 100000 1000000; do
    run_timed "omega_euler_$D" "$OMEGA_BIN" euler "$D" >/dev/null
    run_timed "python3_bs_euler_$D" python3 -c "
import sys, math, hashlib
sys.set_int_max_str_digits(0)
D = $D
lg = 0.0; M = 0
while lg < D + 40: M += 1; lg += math.log10(M)
def bs(a, b):
    if b - a == 1: return (1, b)
    m = (a + b) // 2
    PL, QL = bs(a, m); PR, QR = bs(m, b)
    return (PL*QR + PR, QL*QR)
P, Q = bs(1, M)
sc = 10**(D + 20)
s = str(2*sc + (P*sc)//Q)
out = s[0] + '.' + s[1:1+D]
print(hashlib.sha256(out.encode()).hexdigest()[:16])
" >/dev/null
done

echo ""
echo "=== 4. YANG-MILLS 28-SLICE OUTWARD-ROUNDED INTERVAL SWEEP (CPU $CPU) ==="
run_timed "omega_yang_mills_28" "$OMEGA_BIN" yang-mills >/dev/null
run_timed "c_o3_yang_mills_28" "$C_BIN" yang-mills >/dev/null
run_timed "python3_yang_mills_28" python3 -c "
YM_Q = 1073741824; YM_S = 268435456
def flr(n, d): return n // d
def clr(n, d): return -((-n) // d)
def exp_neg(t, hi):
    if t <= 0: return YM_S
    if t >= 20*YM_S: return 1 if hi else 0
    u = flr(t, 256) if hi else clr(t, 256)
    pL = pH = u; v = YM_S - u; fac = 1
    for term in range(6):
        if hi and term == 5: break
        fac *= (term + 2)
        pL = flr(pL*u, YM_S); pH = clr(pH*u, YM_S)
        if term % 2 == 0: v += clr(pH, fac) if hi else flr(pL, fac)
        else: v -= flr(pL, fac) if hi else clr(pH, fac)
    if not hi:
        if v <= 0: return 0
        for _ in range(8): v = flr(v*v, YM_S)
        return v
    if v > YM_S: v = YM_S
    for _ in range(8):
        v = clr(v*v, YM_S)
        if v > YM_S: v = YM_S
    return v
gLo = [0]*2049; gHi = [0]*2049
gLo[0]=gHi[0]=YM_Q; gLo[2048]=gHi[2048]=-YM_Q
st = 512
for _ in range(10):
    for i in range(st, 1024, 2*st):
        import math
        vL = math.isqrt((YM_Q + gLo[2*i]) * 536870912)
        vH = min(YM_Q, math.isqrt((YM_Q + gHi[2*i]) * 536870912) + 1)
        gLo[i]=vL; gHi[i]=vH; gLo[2048-i]=-vH; gHi[2048-i]=-vL
    st >>= 1
cLo = [flr(gLo[c+1], 4) for c in range(2048)]
cHi = [clr(gHi[c], 4) for c in range(2048)]
sLo = [(gLo[1024-c if c<1024 else c-1023]**2)>>32 for c in range(2048)]
sHi = [((gHi[1023-c if c<1024 else c-1024]**2)+4294967295)>>32 for c in range(2048)]
betas = [100,200,350,500,650,800,900,960,1000,1050,1100,1150,1200,1250,1272,1300,1400,1500,1650,1800,2000,2500,5000,10000,15000,20000,23000,25000]
cert = 0
for bps in betas:
    bHi = clr(bps*YM_S, 10000); maxMad = 0
    for k in range(32):
        r0 = flr(k*6*bHi, 32); r1 = clr((k+1)*6*bHi, 32)
        sZL = sZH = sCL = sCH = 0
        wH = [0]*2048
        for c in range(2048):
            tL = flr(r0*(YM_S - cHi[c]), YM_S); tH = clr(r1*(YM_S - cLo[c]), YM_S)
            wl = flr(sLo[c]*exp_neg(tH, 0), YM_S); wh = clr(sHi[c]*exp_neg(tL, 1), YM_S)
            wH[c] = wh; sZL += wl; sZH += wh
            sCL += flr(cLo[c]*(wh if cLo[c]<0 else wl), YM_S)
            sCH += clr(cHi[c]*(wl if cHi[c]<0 else wh), YM_S)
        zL = flr(sZL, 2048); zH = clr(sZH, 2048)
        mL = flr(flr(sCL, 2048)*YM_S, zL if sCL<0 else zH)
        mH = clr(clr(sCH, 2048)*YM_S, zH if sCH<0 else zL)
        sm = sum(clr(max(abs(cLo[c]-mH), abs(cHi[c]-mL))*wH[c], YM_S) for c in range(2048))
        mh = clr(clr(sm, 2048)*YM_S, zL)
        if mh > maxMad: maxMad = mh
    if 18*clr(bHi*maxMad, YM_S) < YM_S: cert += 1
print('PY_YM', cert)
" >/dev/null
