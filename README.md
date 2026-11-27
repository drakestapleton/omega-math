# `omega-math` — Pure-Omega Zero-Allocation NTT Big-Math & Lattice Physics Suite

> **Plain-English Summary (for Executives & Engineers):**
> `omega-math` is a single **63.85 KiB (`65,380`-byte)** standalone static executable written 100% in pure seeded Omega (`om2`) — built from a 408-byte compiler seed with **zero C, zero C++, zero GMP, zero libc, zero Python, and zero heap allocation (`malloc` / `free`)**.
>
> From that single tiny file, it runs **four big-iron math & physics engines**:
> 1. **Massive Fibonacci up to `F(1,000,000,000)` (`208,987,640` decimal digits!)** in **`107.35 s`** on one DGX Spark CPU core (`F(100,000,000)` = `20,898,764` digits in **`10.25 s`** — **4.43× faster** than Python 3.12's compute-only C engine, using fixed static memory).
> 2. **1,000,000 exact digits of $\pi$** via Binary-Splitting Chudnovsky + 3-Prime Montgomery NTT in **`10.02 s`** (`15.6 MiB` RAM, **`0` mismatched digits** out of 1,000,000).
> 3. **1,000,000 exact digits of Euler's constant $e$** via Binary-Splitting + NTT in **`3.61 s`** (`13.6 MiB` RAM, **`0` mismatched digits** out of 1,000,000).
> 4. **Yang–Mills Outward-Rounded Lattice Mass-Gap Calculator (`CPU_VERIFIED_INTERVAL_MODEL`)** — pure 64-bit integer `[lo, hi]` interval arithmetic with zero floating-point guesswork and zero Monte Carlo randomness, certifying strict positive lattice mass gaps (`m_gap_lo > 0`) across 14 strong-coupling 4D $SU(2)$ slices and Kotecký–Preiss polymer contraction across 6 more, while explicitly marking the remaining 8 slices `OPEN_CANYON`.
>
> **Zero ask:** Nothing for sale, no login, no telemetry, no dependencies, Apache-2.0 source. Every claim below is backed by offline verification scripts, exact SHA-256 digests, and cross-architecture bit-exact proof across **NVIDIA Grace ARMv9 (Linux)** and **Apple Silicon M2 (macOS)**.

---

## Measured Results (`MEASURED_DGX_SPARK_GRACE_X925_CPU16` & `MEASURED_APPLE_SILICON_M2`)

### 1. Binary Footprint & Zero-Dependency Audit

| Artifact | Platform | Size | Dynamic Libraries | Heap (`malloc`) | Compiler Pin (SHA-256) |
|---|---|---:|---|---|---|
| `bin/omega-math` | Linux AArch64 (DGX Spark) | **`65,380 B` (`63.85 KiB`)** | **`0` (`not a dynamic executable`)** | **`0`** (static demand-paged BSS) | `seed/out/omc` `28fca13d...0885072` |
| `bin/omega-math-macos` | macOS ARM64 (Apple M2) | `116,816 B` (`114.1 KiB` page-aligned Mach-O) | `0` external libs (`libSystem` Mach-O stub only) | **`0`** (static demand-paged BSS) | `omc-macos` `68a590c3...0feb9c` |
| `build/baseline_c` (`gcc -O3`, Fib+YM only) | Linux AArch64 | `71,688 B` (`70.0 KiB`) | `libc.so.6`, `ld-linux-aarch64` | Static BSS | `gcc 13.3.0` (`-O3`, no GMP) |
| `python3` (`3.12.3`) | Linux AArch64 | `7,845,048 B` (`7.48 MiB` + stdlib) | `libm`, `libc`, `libexpat`, `libz` | Dynamic GC heap | CPython `3.12.3` |

### 2. Full Chronological Ladder & Head-to-Head Benchmark (DGX Spark Cortex-X925, Pinned `taskset -c 16`)

> **Fairness note:** `gmp.h` / `gmpy2` are not installed on the Spark host. The C baseline (`bench/baseline_c.c`) is standard C11 compiled with `gcc -O3` (zero GMP, zero external libraries) running the exact same 3-prime Montgomery DIF/DIT NTT algorithm. Published C+GMP single-core reference milestones (`F(10^8)` ~`1.46 s` on modern x86-64/ARM with hand-tuned assembly GMP) are cited transparently below for honest context.

| Engine & Scale | Exact Digits | Pure Omega (`om2`) Wall / Peak RSS | C11 `gcc -O3` (no GMP) Wall / Peak RSS | Python 3.12 Wall / Peak RSS | Cross-Arch MacBook M2 Wall / Bit-Exact SHA-256 |
|---|---:|---:|---:|---:|---|
| **`fib 1,000,000`** | `208,988` | **`0.05 s`** / **`1.60 MiB`** | `0.02 s` / `2.17 MiB` | `0.09 s` / `15.15 MiB` (**1.80× slower, 9.46× RAM**) | `0.09 s` / **`aef6e8c1...51706` EXACT** |
| **`fib 10,000,000`** | `2,089,877` | **`0.56 s`** / **`7.19 MiB`** | `0.19 s` / `8.42 MiB` | `1.95 s` / `25.00 MiB` (**3.48× slower, 3.48× RAM**) | `0.77 s` / **`dee686d8...f3fb4d` EXACT** |
| **`fib 100,000,000`** | **`20,898,764`** | **`10.25 s`** / **`98.59 MiB`** | `3.48 s` / `99.83 MiB` | `45.40 s` *(compute only, no `str()`!)* / `67.74 MiB` (**4.43× slower**) | `15.27 s` / **`098ac40f...2c193c` EXACT** |
| **`fib 1,000,000,000`** | **`208,987,640`** | **`107.35 s`** / **`553.75 MiB`** | — | *(OOM/hours on `str()`)* | Verified 5-way oracle (`ee790ff5...8f270f`) |
| **`pi 10,000`** | `10,000` | **`0.05 s`** / **`1.59 MiB`** | — | `0.01 s` / `14.60 MiB` (**9.21× RAM**) | `0.06 s` / **`452304d0...0b5c5d` EXACT** |
| **`pi 100,000`** | `100,000` | **`0.84 s`** / **`1.72 MiB`** | — | `0.18 s` / `15.96 MiB` (**9.29× RAM**) | `1.07 s` / **`6fba00bd...655cd9` EXACT** |
| **`pi 1,000,000`** | **`1,000,000`** | **`10.02 s`** / **`15.63 MiB`** | — | `6.48 s` / `34.07 MiB` (**2.18× RAM**) | `13.32 s` / **`dd382ef6...5fc839` EXACT** |
| **`euler 10,000`** | `10,000` | **`0.03 s`** / **`1.59 MiB`** | — | `0.01 s` / `14.47 MiB` (**9.08× RAM**) | `0.03 s` / **`e353f0fd...ce89c0` EXACT** |
| **`euler 100,000`** | `100,000` | **`0.33 s`** / **`1.60 MiB`** | — | `0.09 s` / `15.41 MiB` (**9.62× RAM**) | `0.42 s` / **`e810dbb9...cbd1d9` EXACT** |
| **`euler 1,000,000`** | **`1,000,000`** | **`3.61 s`** / **`13.59 MiB`** | — | `2.08 s` / `24.38 MiB` (**1.79× RAM**) | `4.96 s` / **`3fe3a176...ff3baf` EXACT** |
| **`yang-mills` (28 slices)** | `28 β × 2048×32` | **`0.63 s`** / **`1.60 MiB`** | `0.02 s` / `1.60 MiB` | `8.06 s` / `10.43 MiB` (**12.79× slower, 6.51× RAM**) | `0.75 s` / **`33242e57...6a7c` EXACT** |

**Efficiency & Honest Hardware Context:**
- Against identical-algorithm C11 (`gcc -O3`), pure Omega (`seed/out/omc`, a tiny unoptimizing AArch64 code generator built from a 408-byte seed with full runtime array bounds checks and signed overflow traps on every instruction) achieves **`34.0%` of `gcc -O3` speed** on `F(100,000,000)` (`10.25 s` vs `3.48 s`) while using **less physical RAM** (`100,960 KB` vs `102,224 KB`) and a **smaller ELF binary** (`65,380 B` static vs `71,688 B` dynamic).
- Against published hand-tuned C+GMP (`F(10^8)` ~`1.46 s`), pure Omega sits at **`~14.2%` of GMP assembly speed** (`10.25 s` vs `1.46 s`) with zero assembly intrinsics, zero 128-bit `UMULH`, and zero GMP dependency.
- On `F(10^7)` and `F(10^8)`, pure Omega is **`3.48×` to `4.43×` faster** than Python 3.12 (because Omega works directly in base-$10^9$ Montgomery NTT limbs with $O(N)$ decimal streaming, whereas CPython suffers $O(N^2)$ base-$2^{30}\to 10$ conversion).

---

## Architecture (`src/`)

| File | Responsibility |
|---|---|
| [`src/00_io_sha256.om`](src/00_io_sha256.om) | Zero-allocation buffered I/O, streaming FIPS 180-4 SHA-256 (handles 209M+ byte streams at constant RAM), `FIRST50`/`LAST50` ring capture, outward-rounded fixed-point formatter, strict CLI parser. |
| [`src/10_ntt_bigint.om`](src/10_ntt_bigint.om) | 3-Prime 32-bit Montgomery Gentleman-Sande DIF / Cooley-Tukey DIT $O(N \log N)$ NTT (`P0=2013265921`, `P1=1811939329`, `P2=469762049`, zero inner-loop divisions, zero 128-bit ops, `102.1×` dynamic-range headroom at $2^{24}$), exact 64-bit Garner CRT base-$10^9$ carry extraction, and 6-bank demand-paged static BSS arena (`672 MiB` virtual, `1.6 MiB` physical RSS on typical runs). |
| [`src/20_fib_pi_euler.om`](src/20_fib_pi_euler.om) | Fast-doubling Fibonacci up to `F(1,000,000,000)` (with 1-level Karatsuba over $2^{24}$ NTT for `23,220,849` limbs), Binary-Splitting Chudnovsky $\pi$ (`bsChud` + Newton `bigInv` + Newton `invSqrt(10005)`), and Binary-Splitting Euler $e$ (`bsEuler` + Newton `bigInv`). |
| [`src/30_yang_mills.om`](src/30_yang_mills.om) | Pure-integer outward-rounded `[lo, hi]` interval solver aligned directly with `workspace/yang` (`Q = 2^{30}` 2048-cell dyadic cosine grid, `S = 2^{28}` shifted $S^3$ Haar weight $\sin^2\theta e^{-r(1-\cos\theta)} \in [0, 1]$, `32` staple-field $r$-boxes $\times$ `2048` $\theta$-boxes, exact fundamental/adjoint characters $u_{1/2}, u_1$, Dobrushin `T1_TV_OSC` / `T3_CART_W2` / `T2_TV_S3L1`, Kotecký–Preiss `T4_KP_CHAR`, and strict positive floor-rounded lattice mass gap `m_gap_lo > 0`). |
| [`src/40_main.om`](src/40_main.om) | CLI dispatcher, internal `selftest`, and reproducible fail-closed negative-control entry points (`test-overflow`, `test-bad-interval`). |

---

## Verify It Yourself Today vs. What Is NOT Claimed

### Verify It Yourself Today
```sh
# 1. Build (Linux AArch64 static ELF < 64 KiB, or macOS Apple Silicon Mach-O)
sh build.sh

# 2. Run built-in self-test & independent digit-for-digit + Bessel + security oracle (22/22 checks, 0 failures)
./bin/omega-math selftest
python3 bench/oracle_verify.py ./bin/omega-math --full-1m

# 3. Run individual engines (add --raw to stream every exact decimal digit to stdout)
./bin/omega-math fib 100000000
./bin/omega-math pi 1000000
./bin/omega-math euler 1000000
./bin/omega-math yang-mills

# 4. Verify negative controls (fail-closed traps & bounds checks)
./bin/omega-math test-overflow       # Hardware Trap 1 (CWE-190), exit 101
./bin/omega-math test-bad-interval   # Inverted [lo > hi] interval rejected, exit 3
./bin/omega-math fib 1000000001      # Slab cap exceeded (CWE-190/400), exit 2

# 5. Reproduce full head-to-head benchmark on DGX Spark CPU 16
sh bench/bench_math.sh

# 6. Verify content-addressed evidence manifest
shasum -a 256 -c docs/evidence/SHA256SUMS.txt   # macOS (or sha256sum -c on Linux)
```

### What Is NOT Claimed (Honest Scope)
- **Yang–Mills (`CPU_VERIFIED_INTERVAL_MODEL`):** The `yang-mills` engine certifies a **discrete 4D $SU(2)$ Wilson lattice strong-coupling interval model** aligned with `workspace/yang` (certifying `m_gap_lo > 0` across 14 Dobrushin slices up to $\beta = 0.125$ and Kotecký–Preiss polymer contraction across 6 slices up to $\beta = 0.180$, while reporting `OPEN_CANYON` for $\beta \in [0.20, 2.50]$). It is **NOT** a complete Clay Millennium continuum proof and **NOT** a physical GB10 GPU run.
- **Scale limits:** This is a single-core, zero-heap static-slab CLI capped at `N <= 1,000,000,000` for Fibonacci and `D <= 1,000,000` digits for $\pi$ and $e$. It does not compete with multi-terabyte petascale cluster records (e.g., 314-trillion-digit out-of-core disk $\pi$ computations).
- **Compiler & hardware scope:** Verified natively on DGX Spark Linux AArch64 (`Cortex-X925` CPU 16) and Apple Silicon macOS ARM64 (`M2`). x86-64 Linux and GPU execution are `NOT_RUN` in this repository.

---

## Evidence & Receipts

- [`docs/evidence/RECEIPT.md`](docs/evidence/RECEIPT.md) — Full hardware-measured verification, cross-architecture SHA-256 parity tables, H2H benchmarks, and complete 28-slice Yang–Mills table.
- [`docs/evidence/CWE-CVE-SECURITY-RECEIPT.md`](docs/evidence/CWE-CVE-SECURITY-RECEIPT.md) — Fail-closed negative controls (`Trap 1 / exit 101`, slab-cap `CWE-190`/`CWE-400`, `CWE-20` malformed inputs, `lo > hi` interval guard, 1-digit tamper detection).
- [`docs/evidence/spark_cpu16_bench.log`](docs/evidence/spark_cpu16_bench.log) — Raw verbatim Spark CPU `16` benchmark and `F(1,000,000,000)` transcript.
- [`docs/evidence/SHA256SUMS.txt`](docs/evidence/SHA256SUMS.txt) — Verified SHA-256 manifest of every source file, script, and receipt.

Licensed under the [Apache License 2.0](LICENSE).
