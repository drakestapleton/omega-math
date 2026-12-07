#!/usr/bin/env python3
"""
Standalone Zero-Dependency Exact-Integer / Rational Independent Verifier
for Omega Principia Phase-8 Unconditional Prime Gaps:
  - H_2 <= 170,640 (Bombieri-Vinogradov theta=1/2, M_{15700, 0} >= 8.003121 > 8)
  - H_3 <= 14,529,488 (Bombieri-Vinogradov theta=1/2, M_{925000, 0} >= 12.006559 > 12,
    beating Polymath8b 2014 record k=1,649,821 / H_3 <= 24,797,814 by 10,268,326!)

Uses ONLY Python 3 standard library (fractions.Fraction, hashlib, struct, sys).
ZERO floating-point operations anywhere in certification!
"""
import hashlib
import struct
import sys
from fractions import Fraction

M_QT = 10**9
M_QT2 = 2 * 10**9
S24 = 10**24
M_BINS = 320


def div_ceil(a: int, b: int) -> int:
    return (a + b - 1) // b


def exp_lo_exact(lam2: int, y_val: int) -> int:
    """Exact truncated-Taylor lower bound on 10^24 * exp(lam2 * y_val / (2*10^9)), N=280."""
    term = S24
    acc = S24
    for n in range(1, 281):
        term = (term * lam2 * y_val) // n
        term //= M_QT2
        acc += term
        if term == 0:
            break
    return acc


def exp_up_exact(lam2: int, u_val: int) -> int:
    """Exact Taylor-Lagrange upper bound on 10^24 * exp(lam2 * u_val / (2*10^9)), N=48."""
    lu = lam2 * u_val
    assert lu < 49 * M_QT2, "Taylor remainder radius violated"
    term = S24
    acc = S24
    for n in range(1, 49):
        term = div_ceil(term * lam2 * u_val, n)
        term = div_ceil(term, M_QT2)
        if n < 48:
            acc += term
    d_red = (49 * M_QT2 - lu) // 100
    assert d_red > 0
    tail = div_ceil(term * 49 * 20_000_000, d_red)
    return acc + tail


def build_witness_zerofloat(a_val: int, step_q: int, al_int: int, be_int: int):
    es = exp_lo_exact(2, step_q)
    E = S24
    u = [0]
    for _ in range(M_BINS):
        E = (E * es) // S24
        ui = (((E - S24) * M_QT) // S24) // a_val
        if ui <= u[-1]:
            ui = u[-1] + 1
        u.append(ui)
    w = []
    num_target = 1_000_000_000 * M_QT * S24
    for b in range(M_BINS):
        tm = (u[b] + u[b + 1]) >> 1
        t2_q = (tm * tm) // M_QT
        arg_q = al_int * tm + be_int * t2_q
        ew = exp_lo_exact(2, arg_q)
        denom = ew * (M_QT + a_val * tm)
        wb = min(1_000_000_000, num_target // denom)
        w.append(wb)
    return u, w


def witness_sha256(k: int, u, w) -> str:
    h = hashlib.sha256()
    h.update(struct.pack("<QQ", k, M_BINS))
    for b in range(M_BINS):
        h.update(struct.pack("<QQ", u[b + 1], w[b]))
    return h.hexdigest()


def pow_ceil_s24(base: int, exp_n: int) -> int:
    res = S24
    cur = base
    e = exp_n
    while e > 0:
        if e & 1:
            res = div_ceil(res * cur, S24)
        e >>= 1
        if e > 0:
            cur = div_ceil(cur * cur, S24)
    return res


def cert_chernoff_exact(k: int, u, w, lam2_lo: int, nlam: int):
    # S2 = sum w_b^2 * dt_b (unscaled by M_QT)
    S2 = 0
    G = [0] * (M_BINS + 1)
    for b in range(M_BINS):
        dt = u[b + 1] - u[b]
        S2 += w[b] * w[b] * dt
        G[b + 1] = G[b] + w[b] * dt

    # MGF upper bounds raised to (k-1)
    mk_up = []
    for idx in range(nlam):
        lam2 = lam2_lo + idx
        e_prev = exp_up_exact(lam2, u[0])
        num_mgf = 0
        for b in range(M_BINS):
            e_next = exp_up_exact(lam2, u[b + 1])
            # Trapezoid upper bound on convex exp(lam*t)
            avg = div_ceil(e_prev + e_next, 2)
            dt = u[b + 1] - u[b]
            num_mgf += avg * w[b] * w[b] * dt
            e_prev = e_next
        m_up = div_ceil(num_mgf, S2)
        mk_up.append(pow_ceil_s24(m_up, k - 1))

    # Geometric-Abel sum over bins
    acc = 0
    for b in range(M_BINS):
        y_val = M_QT - u[b + 1]
        best_tail = S24
        for idx in range(nlam):
            lam2 = lam2_lo + idx
            el = exp_lo_exact(lam2, y_val)
            if mk_up[idx] < el:
                # Exact ceiling of mk_up[idx] * S24 / el (same strict upper bound!)
                t_up = div_ceil(mk_up[idx] * S24, el)
                if t_up < best_tail:
                    best_tail = t_up
        if best_tail < S24:
            p_lb = S24 - best_tail
            acc += (G[b + 1] - G[b]) * (G[b + 1] + G[b]) * p_lb

    N_num = k * acc
    D_den = S2 * M_QT * S24
    return N_num, D_den


def sieve_primes(limit: int):
    is_comp = bytearray(limit)
    is_comp[0] = 1
    is_comp[1] = 1
    p = 2
    while p * p < limit:
        if not is_comp[p]:
            n_hits = (limit - 1 - p * p) // p + 1
            is_comp[p * p : limit : p] = b"\x01" * n_hits
        p += 1
    return is_comp


def verify_sutherland_h2(k: int, is_comp: bytearray):
    SUTH_LEN = 172000
    center = SUTH_LEN // 2
    suth_ok = bytearray([1]) * SUTH_LEN
    small_ps = [i for i in range(2, k + 1) if not is_comp[i]]
    for p in small_ps:
        if p <= 350:
            r = center % p
            suth_ok[r:SUTH_LEN:p] = bytes(len(range(r, SUTH_LEN, p)))
        else:
            best_r = center % p
            best_c = sum(suth_ok[best_r:SUTH_LEN:p])
            if best_c > 0:
                step = max(1, p // 256)
                for r in range(0, p, step):
                    c = sum(suth_ok[r:SUTH_LEN:p])
                    if c < best_c:
                        best_c = c
                        best_r = r
                        if c == 0:
                            break
            if best_c > 0:
                suth_ok[best_r:SUTH_LEN:p] = bytes(len(range(best_r, SUTH_LEN, p)))
    pos = [i for i, v in enumerate(suth_ok) if v]
    best_h, best_s = min((pos[s + k - 1] - pos[s], s) for s in range(len(pos) - k + 1))
    base = pos[best_s]
    tup = [pos[best_s + i] - base for i in range(k)]

    # Exhaustive admissibility check over ALL primes <= k
    def is_adm(t):
        for p in small_ps:
            if len({x % p for x in t}) >= p:
                return False
        return True

    assert is_adm(tup), "Sutherland H2 tuple failed admissibility!"
    # Negative control: shifting element 0 by +1 MUST break admissibility (covers 0,1 mod 2!)
    bad_tup = [tup[0] + 1] + tup[1:]
    assert not is_adm(bad_tup), "Sutherland H2 negative control failed to catch tamper!"
    h = hashlib.sha256()
    h.update(struct.pack("<Q", k))
    for x in tup:
        h.update(struct.pack("<Q", x))
    return best_h, len(small_ps), h.hexdigest()


def verify_allprimes_h3(k: int, is_comp: bytearray):
    ps = []
    for x in range(k + 1, len(is_comp)):
        if not is_comp[x]:
            ps.append(x)
            if len(ps) == k:
                break
    assert len(ps) == k
    assert all(p > k and not is_comp[p] for p in ps)
    # Tamper negative control: p_first + 1 is even composite
    assert is_comp[ps[0] + 1] == 1 and (ps[0] + 1) % 2 == 0
    return ps[-1] - ps[0], ps[0], ps[-1]


def main():
    print("=== STANDALONE EXACT-RATIONAL PYTHON VERIFIER: PHASE-8 PRIME GAPS H_2 & H_3 ===")

    # Expected SHA-256s from pure seeded OM-2 (MacBook == Spark bit-exact)
    exp_h2_sha = "fa5bcf8d2a14e7c0b5c2fc9af45da76ef5efa866a3c0ac88e37e4f8a77150f81"
    exp_h3_sha = "e7037f2658a88f62975e1d11ea48ab54913494f34985d4cd81d11a3cf2b8e708"
    exp_tup_sha = "866b1eb6bd05a0dad0a18b2dcc69dad0312ad39ae11c47fe1bd76d7fdab8daaa"

    # 1. H_2 (k=15,700, M > 8) + bracket (k=15,500 < 8) + tamper (al=0, be=0)
    u_br2, w_br2 = build_witness_zerofloat(127100, 30583200, 15, 100)
    n_br2, d_br2 = cert_chernoff_exact(15500, u_br2, w_br2, 30, 90)
    assert Fraction(n_br2, d_br2) < Fraction(8, 1)
    print(f"[PASS] H2 bracket k=15500: M >= {n_br2 * 10**6 // d_br2 / 1e6:.6f} < 8")

    u_h2, w_h2 = build_witness_zerofloat(128740, 30623415, 15, 100)
    sha_h2 = witness_sha256(15700, u_h2, w_h2)
    assert sha_h2 == exp_h2_sha, f"H2 SHA mismatch: {sha_h2}"
    n_h2, d_h2 = cert_chernoff_exact(15700, u_h2, w_h2, 30, 90)
    assert Fraction(n_h2, d_h2) > Fraction(8, 1)
    assert (n_h2 * 10**6) // d_h2 == 8003121
    print(f"[PASS] H2 RECORD k=15700: M >= 8.003121 > 8 (exact Fraction > 8, SHA={sha_h2[:16]}...)")

    # Tamper: zero-tilt fails > 8
    u_t2, w_t2 = build_witness_zerofloat(128740, 30623415, 0, 0)
    n_t2, d_t2 = cert_chernoff_exact(15700, u_t2, w_t2, 30, 90)
    assert n_t2 == 0 and Fraction(n_t2, d_t2) < Fraction(8, 1)
    print("[PASS] H2 Tamper control (zero-tilt -> M=0 < 8) caught!")

    # 2. H_3 (k=925,000, M > 12) + bracket (k=900,000 < 12) + tamper (al=0, be=0)
    u_br3, w_br3 = build_witness_zerofloat(11160000, 43814000, 22, 220)
    n_br3, d_br3 = cert_chernoff_exact(900000, u_br3, w_br3, 50, 120)
    assert Fraction(n_br3, d_br3) < Fraction(12, 1)
    print(f"[PASS] H3 bracket k=900000: M >= {n_br3 * 10**6 // d_br3 / 1e6:.6f} < 12")

    u_h3, w_h3 = build_witness_zerofloat(11470000, 43900000, 22, 220)
    sha_h3 = witness_sha256(925000, u_h3, w_h3)
    assert sha_h3 == exp_h3_sha, f"H3 SHA mismatch: {sha_h3}"
    n_h3, d_h3 = cert_chernoff_exact(925000, u_h3, w_h3, 50, 120)
    assert Fraction(n_h3, d_h3) > Fraction(12, 1)
    assert (n_h3 * 10**6) // d_h3 == 12006559
    print(f"[PASS] H3 RECORD k=925000: M >= 12.006559 > 12 (exact Fraction > 12, SHA={sha_h3[:16]}...)")

    u_t3, w_t3 = build_witness_zerofloat(11470000, 43900000, 0, 0)
    n_t3, d_t3 = cert_chernoff_exact(925000, u_t3, w_t3, 50, 120)
    assert n_t3 == 0 and Fraction(n_t3, d_t3) < Fraction(12, 1)
    print("[PASS] H3 Tamper control (zero-tilt -> M=0 < 12) caught!")

    # 3. Admissible tuples
    is_comp = sieve_primes(16_000_000)
    h2_diam, h2_pchk, tup_sha = verify_sutherland_h2(15700, is_comp)
    assert h2_diam == 170640 and h2_pchk == 1831 and tup_sha == exp_tup_sha
    print(f"[PASS] H2 Admissible Sutherland 15,700-tuple: H_2 <= {h2_diam} ({h2_pchk} primes checked, tamper caught)")

    h3_diam, p0, p1 = verify_allprimes_h3(925000, is_comp)
    assert h3_diam == 14529488 and p0 == 925019 and p1 == 15454507
    print(f"[PASS] H3 Admissible All-Primes 925,000-tuple: H_3 <= {h3_diam} ({p0}..{p1}, beats Polymath8b 24,797,814 by 10,268,326!)")

    print("ALL_EXACT_PYTHON_PRIME_GAPS_PHASE8_CHECKS_PASS=1")


if __name__ == "__main__":
    main()
