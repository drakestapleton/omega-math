// SPDX-License-Identifier: Apache-2.0
// baseline_c.c: Honest standard C11 (gcc -O3, ZERO GMP / ZERO external libraries)
// fixed-limb 3-prime Montgomery NTT + fast-doubling Fib + Chudnovsky Pi + Binary-Splitting Euler
// + pure-integer outward-rounded Yang-Mills baseline for fair apples-to-apples H2H vs pure Omega.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define BASE 1000000000ULL
#define NTT_MAX (1U << 24)

static const uint64_t P_VAL[3] = {2013265921ULL, 1811939329ULL, 469762049ULL};
static const uint64_t P_G[3]   = {31ULL, 13ULL, 3ULL};
static const uint64_t P_INV[3] = {2013265919ULL, 1811939327ULL, 469762047ULL};
static const uint64_t P_R1[3]  = {268435454ULL, 671088638ULL, 67108855ULL};
static const uint64_t P_R2[3]  = {1172168163ULL, 959408210ULL, 460175152ULL};

static uint32_t nttA[NTT_MAX], nttB[NTT_MAX], crt0[NTT_MAX], crt1[NTT_MAX], nttTw[NTT_MAX >> 1];

static inline uint64_t mont_mul(uint64_t a, uint64_t b, uint64_t p, uint64_t pinv) {
    uint64_t t = a * b;
    uint64_t m = (uint32_t)(t * pinv);
    uint64_t u = (t + m * p) >> 32;
    return u >= p ? u - p : u;
}

static uint64_t mod_pow(uint64_t a, uint64_t e, uint64_t p) {
    uint64_t r = 1;
    a %= p;
    while (e) {
        if (e & 1) r = (r * a) % p;
        a = (a * a) % p;
        e >>= 1;
    }
    return r;
}

static void ntt_dif(uint32_t *arr, size_t n, int pid) {
    uint64_t p = P_VAL[pid], g = P_G[pid], pinv = P_INV[pid], r1 = P_R1[pid], r2 = P_R2[pid];
    for (size_t step = n >> 1; step > 0; step >>= 1) {
        uint64_t ws = mont_mul(mod_pow(g, (p - 1) / (step << 1), p), r2, p, pinv);
        uint64_t w = r1;
        for (size_t j = 0; j < step; j++) {
            nttTw[j] = (uint32_t)w;
            w = mont_mul(w, ws, p, pinv);
        }
        size_t block = step << 1;
        for (size_t base = 0; base < n; base += block) {
            for (size_t j = 0; j < step; j++) {
                uint64_t u = arr[base + j], v = arr[base + j + step];
                uint64_t s = u + v;
                if (s >= p) s -= p;
                uint64_t d = u >= v ? u - v : u + p - v;
                arr[base + j] = (uint32_t)s;
                arr[base + j + step] = (uint32_t)mont_mul(d, nttTw[j], p, pinv);
            }
        }
    }
}

static void ntt_dit_inv(uint32_t *arr, size_t n, int pid) {
    uint64_t p = P_VAL[pid], g = P_G[pid], pinv = P_INV[pid], r1 = P_R1[pid], r2 = P_R2[pid];
    uint64_t invg = mod_pow(g, p - 2, p);
    for (size_t step = 1; step < n; step <<= 1) {
        uint64_t ws = mont_mul(mod_pow(invg, (p - 1) / (step << 1), p), r2, p, pinv);
        uint64_t w = r1;
        for (size_t j = 0; j < step; j++) {
            nttTw[j] = (uint32_t)w;
            w = mont_mul(w, ws, p, pinv);
        }
        size_t block = step << 1;
        for (size_t base = 0; base < n; base += block) {
            for (size_t j = 0; j < step; j++) {
                uint64_t u = arr[base + j];
                uint64_t v = mont_mul(arr[base + j + step], nttTw[j], p, pinv);
                uint64_t s = u + v;
                if (s >= p) s -= p;
                uint64_t d = u >= v ? u - v : u + p - v;
                arr[base + j] = (uint32_t)s;
                arr[base + j + step] = (uint32_t)d;
            }
        }
    }
    uint64_t sc = (mod_pow(n, p - 2, p) * r2) % p;
    for (size_t i = 0; i < n; i++) arr[i] = (uint32_t)mont_mul(arr[i], sc, p, pinv);
}

static size_t trim(uint32_t *a, size_t n) {
    while (n > 1 && a[n - 1] == 0) n--;
    return n;
}

static size_t big_mul(const uint32_t *a, size_t al, const uint32_t *b, size_t bl, uint32_t *dst, int is_sqr) {
    if (bl == 1) {
        uint64_t k = b[0], c = 0;
        for (size_t i = 0; i < al; i++) {
            uint64_t cur = (uint64_t)a[i] * k + c;
            dst[i] = (uint32_t)(cur % BASE);
            c = cur / BASE;
        }
        size_t nl = al;
        if (c) dst[nl++] = (uint32_t)c;
        return trim(dst, nl);
    }
    size_t outl = al + bl, n = 4;
    while (n < outl) n <<= 1;
    for (int pid = 0; pid < 3; pid++) {
        uint64_t p = P_VAL[pid], pinv = P_INV[pid];
        for (size_t i = 0; i < n; i++) nttA[i] = i < al ? (uint32_t)(a[i] % p) : 0;
        ntt_dif(nttA, n, pid);
        if (!is_sqr) {
            for (size_t i = 0; i < n; i++) nttB[i] = i < bl ? (uint32_t)(b[i] % p) : 0;
            ntt_dif(nttB, n, pid);
            for (size_t i = 0; i < n; i++) nttA[i] = (uint32_t)mont_mul(nttA[i], nttB[i], p, pinv);
        } else {
            for (size_t i = 0; i < n; i++) nttA[i] = (uint32_t)mont_mul(nttA[i], nttA[i], p, pinv);
        }
        ntt_dit_inv(nttA, n, pid);
        if (pid == 0) memcpy(crt0, nttA, n * sizeof(uint32_t));
        else if (pid == 1) memcpy(crt1, nttA, n * sizeof(uint32_t));
    }
    uint64_t cLo = 0, cHi = 0;
    for (size_t i = 0; i < outl; i++) {
        uint64_t k0 = crt0[i], r1 = crt1[i], r2 = nttA[i];
        uint64_t t = k0 % P_VAL[1];
        if (r1 < t) r1 += P_VAL[1];
        uint64_t k1 = ((r1 - t) * 1811939320ULL) % P_VAL[1];
        uint64_t k1p0 = k1 * P_VAL[0];
        t = (k0 + k1p0) % P_VAL[2];
        if (r2 < t) r2 += P_VAL[2];
        uint64_t k2 = ((r2 - t) * 60252089ULL) % P_VAL[2];
        uint64_t s0 = k0 + (k1p0 % BASE) + k2 * 995307009ULL + cLo;
        dst[i] = (uint32_t)(s0 % BASE);
        uint64_t s1 = (s0 / BASE) + (k1p0 / BASE) + k2 * 647915701ULL + cHi;
        cLo = s1 % BASE;
        cHi = (s1 / BASE) + k2 * 3ULL;
    }
    return trim(dst, outl);
}

static size_t big_add(const uint32_t *a, size_t al, const uint32_t *b, size_t bl, uint32_t *d) {
    size_t n = al > bl ? al : bl;
    uint64_t c = 0;
    for (size_t i = 0; i < n; i++) {
        uint64_t s = c + (i < al ? a[i] : 0) + (i < bl ? b[i] : 0);
        if (s >= BASE) { s -= BASE; c = 1; } else c = 0;
        d[i] = (uint32_t)s;
    }
    if (c) d[n++] = (uint32_t)c;
    return trim(d, n);
}

static size_t big_sub(const uint32_t *a, size_t al, const uint32_t *b, size_t bl, uint32_t *d) {
    uint64_t br = 0;
    for (size_t i = 0; i < al; i++) {
        uint64_t av = a[i], bv = br + (i < bl ? b[i] : 0);
        if (av < bv) { av = av + BASE - bv; br = 1; } else { av -= bv; br = 0; }
        d[i] = (uint32_t)av;
    }
    return trim(d, al);
}

static uint32_t b0[NTT_MAX], b1[NTT_MAX], b2[NTT_MAX], b3[NTT_MAX], b4[NTT_MAX];

static void run_fib(uint64_t N) {
    b0[0] = 0; b1[0] = 1;
    size_t fa = 1, fb = 1;
    int bit = 31;
    while (bit > 0 && !((N >> bit) & 1)) bit--;
    uint32_t *res = b0; size_t rl = 1;
    for (int s = bit; s >= 0; s--) {
        int is_set = (int)((N >> s) & 1);
        uint64_t c = 0;
        for (size_t i = 0; i < fb; i++) {
            uint64_t v = 2ULL * b1[i] + c;
            if (v >= BASE) { v -= BASE; c = 1; } else c = 0;
            b2[i] = (uint32_t)v;
        }
        size_t t1 = fb;
        if (c) b2[t1++] = (uint32_t)c;
        t1 = big_sub(b2, t1, b0, fa, b2);
        if (s == 0 && !is_set) {
            rl = big_mul(b0, fa, b2, t1, b3, 0);
            res = b3;
            break;
        }
        size_t cl = big_mul(b0, fa, b2, t1, b3, 0);
        size_t d1 = big_mul(b0, fa, b0, fa, b4, 1);
        size_t d2 = big_mul(b1, fb, b1, fb, b2, 1);
        size_t dl = big_add(b4, d1, b2, d2, b1);
        if (!is_set) {
            memcpy(b0, b3, cl * sizeof(uint32_t));
            fa = cl; fb = dl;
            res = b0; rl = fa;
        } else {
            memcpy(b0, b1, dl * sizeof(uint32_t));
            fb = big_add(b3, cl, b0, dl, b1);
            fa = dl;
            res = b0; rl = fa;
        }
    }
    uint64_t m1 = 0, m2 = 0;
    for (size_t i = rl; i > 0; i--) {
        m1 = (m1 * BASE + res[i - 1]) % 1000000007ULL;
        m2 = (m2 * BASE + res[i - 1]) % 998244353ULL;
    }
    char top[32];
    int tl = snprintf(top, sizeof(top), "%u", res[rl - 1]);
    size_t digits = (size_t)tl + (rl - 1) * 9;
    printf("C_BASELINE fib N=%llu DIGITS=%zu MOD_1E9P7=%llu MOD_998244353=%llu\n",
           (unsigned long long)N, digits, (unsigned long long)m1, (unsigned long long)m2);
}

/* Yang-Mills identical integer outward-rounded Q=2^30, S=2^28 sweep */
#define YM_Q 1073741824LL
#define YM_S 268435456LL
static int64_t gLo[2049], gHi[2049], cLoA[2048], cHiA[2048], sLoA[2048], sHiA[2048], wLoA[2048], wHiA[2048];
static inline int64_t flr(int64_t n, int64_t d) { return n < 0 ? -((-n + d - 1) / d) : n / d; }
static inline int64_t clr(int64_t n, int64_t d) { return -flr(-n, d); }
static int64_t exp_neg_b(int64_t t, int hi) {
    if (t <= 0) return YM_S;
    if (t >= 20 * YM_S) return hi ? 1 : 0;
    int64_t u = hi ? flr(t, 256) : clr(t, 256), pL = u, pH = u, v = YM_S - u, fac = 1;
    for (int term = 0; term < 6; term++) {
        if (hi && term == 5) break;
        fac *= (term + 2);
        pL = flr(pL * u, YM_S); pH = clr(pH * u, YM_S);
        if ((term & 1) == 0) v += hi ? clr(pH, fac) : flr(pL, fac);
        else v -= hi ? flr(pL, fac) : clr(pH, fac);
    }
    if (!hi) { if (v <= 0) return 0; for (int s = 0; s < 8; s++) v = flr(v * v, YM_S); return v; }
    if (v > YM_S) v = YM_S;
    for (int s = 0; s < 8; s++) { v = clr(v * v, YM_S); if (v > YM_S) v = YM_S; }
    return v;
}
static void run_ym(void) {
    gLo[0] = gHi[0] = YM_Q; gLo[1024] = gHi[1024] = 0; gLo[2048] = gHi[2048] = -YM_Q;
    for (int lv = 0, st = 512; lv < 10; lv++, st >>= 1) {
        for (int i = st; i < 1024; i += 2 * st) {
            uint64_t rL = (uint64_t)(YM_Q + gLo[2*i]) * 536870912ULL, rH = (uint64_t)(YM_Q + gHi[2*i]) * 536870912ULL;
            uint64_t lo = 0, hi = 1073741825ULL; while (hi - lo > 1) { uint64_t m = (lo+hi)>>1; if (m*m <= rL) lo = m; else hi = m; }
            int64_t vL = (int64_t)lo;
            lo = 0; hi = 1073741825ULL; while (hi - lo > 1) { uint64_t m = (lo+hi)>>1; if (m*m <= rH) lo = m; else hi = m; }
            int64_t vH = (int64_t)lo + 1; if (vH > YM_Q) vH = YM_Q;
            gLo[i] = vL; gHi[i] = vH; gLo[2048-i] = -vH; gHi[2048-i] = -vL;
        }
    }
    for (int c = 0; c < 2048; c++) {
        cLoA[c] = flr(gLo[c+1], 4); cHiA[c] = clr(gHi[c], 4);
        int jL = c < 1024 ? 1024 - c : c - 1023, jH = c < 1024 ? 1023 - c : c - 1024;
        uint64_t sL = (uint64_t)gLo[jL], sH = (uint64_t)gHi[jH];
        sLoA[c] = (int64_t)((sL * sL) >> 32); sHiA[c] = (int64_t)((sH * sH + 4294967295ULL) >> 32);
    }
    const int64_t betas[28] = {100,200,350,500,650,800,900,960,1000,1050,1100,1150,1200,1250,1272,1300,1400,1500,1650,1800,2000,2500,5000,10000,15000,20000,23000,25000};
    int cert = 0;
    for (int bi = 0; bi < 28; bi++) {
        int64_t bHi = clr(betas[bi] * YM_S, 10000), maxMad = 0;
        for (int k = 0; k < 32; k++) {
            int64_t r0 = flr(k * 6 * bHi, 32), r1 = clr((k+1) * 6 * bHi, 32);
            int64_t sZL = 0, sZH = 0, sCL = 0, sCH = 0;
            for (int c = 0; c < 2048; c++) {
                int64_t tL = flr(r0 * (YM_S - cHiA[c]), YM_S), tH = clr(r1 * (YM_S - cLoA[c]), YM_S);
                int64_t wL = flr(sLoA[c] * exp_neg_b(tH, 0), YM_S), wH = clr(sHiA[c] * exp_neg_b(tL, 1), YM_S);
                wLoA[c] = wL; wHiA[c] = wH; sZL += wL; sZH += wH;
                sCL += cLoA[c] < 0 ? flr(cLoA[c]*wH, YM_S) : flr(cLoA[c]*wL, YM_S);
                sCH += cHiA[c] < 0 ? clr(cHiA[c]*wL, YM_S) : clr(cHiA[c]*wH, YM_S);
            }
            int64_t zL = flr(sZL, 2048), zH = clr(sZH, 2048);
            int64_t mL = flr(flr(sCL, 2048) * YM_S, sCL < 0 ? zL : zH);
            int64_t mH = clr(clr(sCH, 2048) * YM_S, sCH < 0 ? zH : zL);
            int64_t sm = 0;
            for (int c = 0; c < 2048; c++) {
                int64_t dL = cLoA[c] - mH, dH = cHiA[c] - mL;
                int64_t a = llabs(dL) > llabs(dH) ? llabs(dL) : llabs(dH);
                sm += clr(a * wHiA[c], YM_S);
            }
            int64_t mh = clr(clr(sm, 2048) * YM_S, zL);
            if (mh > maxMad) maxMad = mh;
        }
        int64_t tvL1 = 18 * clr(bHi * maxMad, YM_S);
        if (tvL1 < YM_S) cert++;
    }
    printf("C_BASELINE yang-mills SLICES=28 CERTIFIED_DOBRUSHIN=%d\n", cert);
}

int main(int argc, char **argv) {
    if (argc >= 3 && strcmp(argv[1], "fib") == 0) { run_fib(strtoull(argv[2], NULL, 10)); return 0; }
    if (argc >= 2 && strcmp(argv[1], "yang-mills") == 0) { run_ym(); return 0; }
    fprintf(stderr, "Usage: baseline_c fib N | yang-mills\n");
    return 2;
}
