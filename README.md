<p align="center"><img src="assets/profile.jpg" width="240" alt="omega-math emblem" /></p>

# `omega-math` — Loop 3 Permissionless Analytic Number Theory Bounds & Zero-Allocation NTT Big-Math Suite

> **Machine-Native Habitat & Loop 3 Positioning (Permissionless Scoreboards, Not Gatekeepers):** Zero cold-outreach pitches to skeptical maintainers and zero waiting in line for journal peer review. `omega-math` is part of the **Machine-Native Habitat & Closed-Loop Compounding** stack — external credibility comes strictly from self-verifying, permissionless wins on canonical open math scoreboards (Erdős #302 density bounds, unconditional Polymath8b prime-gap bounds $H_2, H_3$) and reproducible single-command offline verification challenges (`sh scripts/verify_omega_math.sh`).
>
> **Non-Negotiable Epistemic Floor:** `0 sorry`, `0 native_decide`, `-DwarningAsError=true`, mandatory load-bearing negative controls and mutation kills (`12/12` `neg_ctrl_*` refuted + `3/3` fail-closed traps), multi-node bit-exact MacBook ARM64 == DGX Spark AArch64 parity, `XID_DELTA=N/A` (`CPU_HOST_VERIFIED`, `gpu_verdict: NOT_RUN`), and explicit `OPEN` / `NOT_RUN` / `NOT_QUALIFIED` boundaries. Nothing for sale, no login, no telemetry, Apache-2.0 WITH LLVM-exception source.

## What This Unlocks
`omega-math` unites two pure seeded Omega (`OM-2`) mathematical engines — built with **zero C, zero `gcc`, zero GMP, zero libc, zero CUDA, zero Python runtime dependencies, and zero floating-point arithmetic in all Phase-8 certifiers**:

1. **Phase-7/8 Analytic Number Theory Breakthroughs (`experiments/phase8_analytic_nt/` & `experiments/phase7_sieve_4ch/`):**
   - **Open Erdős Problem #302 — First Sub-`0.850000` Upper Bound:** Breaks the `0.85` barrier with exact rational density bound
     $$d(A) \le \frac{596\,753\,078\,071\,692\,773\,972\,922\,065\,908\,531\,200}{702\,361\,488\,515\,940\,586\,102\,881\,998\,133\,470\,437} = 0.84963810\ldots < \frac{85}{100}$$
     (`361.90 ppm` below `0.85`, beating Phase-7 `0.850719` by `1,081 ppm` and prior literature `140,803,024 / 163,562,355 = 0.860852` by `11,214 ppm`), proved via our new **Winged-Kite Tower (`WK7` `3/7` + `DWK9` `4/9`)** and **Exact Vertex-Dominance + 2-Edge Forced-Branching B&B** (`73` exact jumps up to `K = 525`, `236` total jumps to `max_tau = 7,898`, static Spark ELF `61,084 B`, bit-exact MacBook == Spark SHA-256 `0f39eff6...`).
   - **Unconditional 3-Prime Gaps ($H_2$, Bombieri–Vinogradov $\vartheta = 1/2$):** **`H_2 <= H(15,700) = 170,640`** (`M_{15700, 0} >= 8.003121 > 8`, Sutherland shifted-sieve admissible 15,700-tuple beating Phase-7 `182,468` by `11,828` and Polymath8b 2014 `398,130` by `2.333x`).
   - **Unconditional 4-Prime Gaps ($H_3$, Bombieri–Vinogradov $\vartheta = 1/2$):** **`H_3 <= H(925,000) = 14,529,488`** (`M_{925000, 0} >= 12.006559 > 12`, `925,000` consecutive primes `925,019 .. 15,454,507` smashing Polymath8b 2014's `24,797,814` at `k = 1,649,821` by **`10,268,326`** — `1.784x` smaller $k$, `1.707x` tighter diameter).
   - **Phase-7 4-Channel Polymath8b Sieve (`1, P_2, P_3, P_4`):** Exact 608-digit BigInt certificate `M_{50, 1/25} = 4.005404 > 4.0043` (`M_{54, 0} = 4.010412 > 4`).
2. **63.85 KiB Zero-Allocation NTT Big-Math & Lattice Physics CLI (`src/`):**
   - Single static Linux AArch64 ELF (**`65,380 B`**, `not a dynamic executable`, zero `malloc`/`free`) running **`F(1,000,000,000)` (`208,987,640` digits)** in `107.35 s` (`F(10^8)` `4.43x` faster than Python 3.12), **1,000,000 exact digits of $\pi$** (`10.02 s`, `15.6 MiB` RAM) and **$e$** (`3.61 s`, `13.6 MiB` RAM), and a pure-integer outward-rounded 4D $SU(2)$ **Yang–Mills strong-coupling interval solver** (`CPU_VERIFIED_INTERVAL_MODEL`).

> **Zero ask & Honest Scope:** Nothing for sale, no login, no telemetry, Apache-2.0 WITH LLVM-exception source. All open conjectures (exact Erdős #302 density, Twin Primes $H_1 = 2$, Clay Millennium continuum Yang–Mills) remain explicitly open. Classical Bombieri–Vinogradov ($\vartheta = 1/2$) and Maynard–Tao sieve positivity are cited as established analytic inputs; every numerical, combinatorial, and algebraic bound below is verified offline by zero-float pure-OM-2 binaries, standalone exact-rational Python double-checkers, and Lean 4 formal proofs.

---

## One-Command Offline Verification

```sh
sh scripts/verify_omega_math.sh
```

This runs end-to-end verification in ~15 seconds:
1. Canonical `Apache-2.0 WITH LLVM-exception` `LICENSE` digest (`c4cdd93a...`), zero `.c`/`.h`/`.cu` files, and bespoke assets.
2. Native build & `selftest` of `omega-math` plus `3/3` fail-closed traps (`test-overflow`, `test-bad-interval`, `fib 1000000001`).
3. `omega-inspector scan --strict` (`CLEAN`) on all three Phase-7/8 analytic NT `.om` certifiers.
4. Live zero-float pure-OM-2 execution of `prime_gaps_phase8_h2_h3.om` with bit-exact SHA-256 verification (`577c85ba...`).
5. Both standalone exact-rational Python double-checkers (`verify_prime_gaps_phase8.py` + `verify_erdos302_phase8.py`, including independent exact B&B on `51/51` jumps `K <= 340` and all tamper negative controls).
6. Standalone zero-Mathlib Lean 4 formal certificate (`lean -DwarningAsError=true experiments/phase8_analytic_nt/OmegaPhase8ExactLaw.lean`).
7. Full content-addressed manifest `shasum -a 256 -c docs/evidence/SHA256SUMS.txt`.

---

## Phase-8 Analytic Number Theory Verified Table (`CPU_HOST_VERIFIED`)

| Problem | Standing / Prior Record | Phase-8 Zero-Float Pure-OM-2 Certified Record | Margin / Gain | MacBook == Spark SHA-256 | Verifier |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Open Erdős #302** (`1/a = 1/b + 1/c`) | `0.860852` (lit.) · `0.850719` (Phase 7) | **`<= 0.84963810 < 0.850000`** (`N_exact / D_exact`) | **`-361.90 ppm` below `0.85`**, `-1,081 ppm` vs P7 | `0f39eff6...8f18ca1a` | [`erdos302_phase8_sub085.om`](experiments/phase8_analytic_nt/erdos302_phase8_sub085.om), [`verify_erdos302_phase8.py`](experiments/phase8_analytic_nt/verify_erdos302_phase8.py) |
| **Unconditional 3-Prime Gaps ($H_2$)** | `398,130` (Polymath8b) · `182,468` (Phase 7) | **`H_2 <= H(15,700) = 170,640`** (`M_{15700,0} >= 8.003121 > 8`) | **`-11,828`** vs P7 (`2.333x` vs Polymath8b) | `577c85ba...12844f3d` | [`prime_gaps_phase8_h2_h3.om`](experiments/phase8_analytic_nt/prime_gaps_phase8_h2_h3.om), [`verify_prime_gaps_phase8.py`](experiments/phase8_analytic_nt/verify_prime_gaps_phase8.py) |
| **Unconditional 4-Prime Gaps ($H_3$)** | `24,797,814` at `k = 1,649,821` (Polymath8b) | **`H_3 <= H(925,000) = 14,529,488`** (`M_{925000,0} >= 12.006559 > 12`) | **`-10,268,326`** (`1.784x` smaller $k$, `1.707x` tighter) | `577c85ba...12844f3d` | [`prime_gaps_phase8_h2_h3.om`](experiments/phase8_analytic_nt/prime_gaps_phase8_h2_h3.om), [`verify_prime_gaps_phase8.py`](experiments/phase8_analytic_nt/verify_prime_gaps_phase8.py) |
| **4-Channel Polymath8b (`1, P_2, P_3, P_4`)** | `M_{50, 1/25} = 4.0043` | **`M_{50, 1/25} = 4.005404 > 4`** (608-digit exact BigInt) | **`+0.001104`** (exact rational) | `33f6cb32...2b2b2abbd` | [`polymath8b_k53_m8.om`](experiments/phase7_sieve_4ch/polymath8b_k53_m8.om) |

## Formal Lean 4 Certificate (`#print axioms` & Broken-Model Negative Controls)

Standalone zero-Mathlib [`experiments/phase8_analytic_nt/OmegaPhase8ExactLaw.lean`](experiments/phase8_analytic_nt/OmegaPhase8ExactLaw.lean) compiles cleanly with `-DwarningAsError=true` (`rc=0`, zero warnings, zero errors) across **BOTH** MacBook Lean `4.32.2` AND DGX Spark Lean `4.36.0` with **bit-exact identical `#print axioms` output** (SHA-256 `d53cca2be0ecc37dc57016d339e38f4188f7b9f8d24aab8dff50f50976c3938a`):
- `sorry_count: 0`, `native_decide_count: 0`
- `axioms: [propext, Classical.choice, Quot.sound]` across all `36 / 36` public theorems (`14` completely axiom-free `[]`, `6` `[propext]`, `11` `[propext, Quot.sound]`, `5` `[propext, Classical.choice, Quot.sound]`, zero custom/unsafe axioms, zero vacuous `h -> h` lemmas).
- Proves universal exact vertex dominance (`tau_vertex_dominance_step`), unit-edge forcing (`tau_unit_edge_force`), 2-edge branching (`tau_two_edge_branch`), universal Wing-Extension Induction (`tau_wing_extension_step` -> `tau_kite_ge_two` -> `tau_wk7_s1s2_ge_three` -> `tau_dwk9_ge_four`), universal weak-LP dual inequality (`weak_lp_dual_sum_bound`), self-similar bootstrap algebra (`erdos302_bootstrap_algebra`), exact 36-digit `erdos302_phase8_strictly_below_085`, Maynard–Tao threshold algebra (`maynard_tao_bv_threshold`), and exact 56-digit `prime_gaps_phase8_h2_m15700_gt_8` & `prime_gaps_phase8_h3_m925000_gt_12`.
- **Broken-model negative controls refuted (`12/12 PASS`):** `neg_ctrl_1_non_dominated_vertex_breaks_tau` through `neg_ctrl_12_strict_threshold_required` (refuting non-dominated deletion, invalid WK7/DWK9 wing pairs, non-fresh wing vertices, fake triples, absurd `0.849000` claim, Phase-7 failing `0.85`, sharp brackets `k=15,500` & `k=900,000`, even-tamper admissibility, `p <= k` admissibility, and non-strict equality boundary).

---

## 63.85 KiB Zero-Allocation NTT Big-Math & Lattice Physics CLI (`src/`)

> **Zero-GCC Purity Note:** Legacy C comparison script `bench/baseline_c.c` has been retired so `omega-math` is 100% pure seeded Omega (`OM-2`) with zero `.c`/`.h` files; historical measured Spark CPU 16 `gcc -O3` reference timings remain archived verbatim in [`docs/evidence/spark_cpu16_bench.log`](docs/evidence/spark_cpu16_bench.log).

| Engine & Scale | Exact Digits | Pure Omega (`om2`) Spark Wall / Peak RSS | Python 3.12 Wall / Peak RSS | Cross-Arch MacBook M2 Bit-Exact SHA-256 |
|---|---:|---:|---:|---|
| **`fib 1,000,000`** | `208,988` | **`0.05 s`** / **`1.60 MiB`** | `0.09 s` / `15.15 MiB` (`1.80x` slower, `9.46x` RAM) | `aef6e8c1...51706` EXACT |
| **`fib 10,000,000`** | `2,089,877` | **`0.56 s`** / **`7.19 MiB`** | `1.95 s` / `25.00 MiB` (`3.48x` slower, `3.48x` RAM) | `dee686d8...f3fb4d` EXACT |
| **`fib 100,000,000`** | **`20,898,764`** | **`10.25 s`** / **`98.59 MiB`** | `45.40 s` *(compute only!)* / `67.74 MiB` (`4.43x` slower) | `098ac40f...2c193c` EXACT |
| **`fib 1,000,000,000`** | **`208,987,640`** | **`107.35 s`** / **`553.75 MiB`** | *(OOM/hours on `str()`)* | Verified 5-way oracle (`ee790ff5...8f270f`) |
| **`pi 1,000,000`** | **`1,000,000`** | **`10.02 s`** / **`15.63 MiB`** | `6.48 s` / `34.07 MiB` (`2.18x` RAM) | `dd382ef6...5fc839` EXACT |
| **`euler 1,000,000`** | **`1,000,000`** | **`3.61 s`** / **`13.59 MiB`** | `2.08 s` / `24.38 MiB` (`1.79x` RAM) | `3fe3a176...ff3baf` EXACT |
| **`yang-mills` (28 slices)** | `28 beta x 2048x32` | **`0.63 s`** / **`1.60 MiB`** | `8.06 s` / `10.43 MiB` (`12.79x` slower, `6.51x` RAM) | `33242e57...6a7c` EXACT |

---

## Sibling Standalone Public Math & Proof-AI Repositories

Every mathematical track discovered under [`omega-principia`](https://github.com/drakestapleton/omega-principia) also ships in its own dedicated standalone repository:
- [`omega-fmm`](https://github.com/drakestapleton/omega-fmm) — 71 live-unbeaten Lille FMM schemes (`-3,336` mults), `fmm-schema.json`, `<9,16,32:2676>`, `<9,16,19:1674>`, uncharted `n=6` strict-ternary atlas, and `0-ULP` FP64-on-BF16 Eisenstein-RNS bridge (43 Zenodo DOIs).
- [`omega-qecc`](https://github.com/drakestapleton/omega-qecc) — 162 live-unbeaten `codetables.de` QECC world records (`d=5..18`), Magma/GF(4)/OM-2 verifiers, and hardware-aware 2D qLDPC codes (`BB(15x6)`, `BB(18x6)`, `BB(12x9)`) (24 Zenodo DOIs).
- [`omega-combinatorics`](https://github.com/drakestapleton/omega-combinatorics) — Legendre Pair `l=195` (`H_392`), Butson Hadamard `BH(46,6)`/`BH(74,6)`/`BH(122,6)` + new non-Kronecker 2-circulant `BH(130,6)`/`BH(182,6)` (72 Zenodo DOIs).
- [`omega-atsp`](https://github.com/drakestapleton/omega-atsp) — Exact `n <= 64` Asymmetric Traveling Salesman solver & public TSPLIB95 exact optima (`10.5281/zenodo.24860366`).
- [`omega-proof-ai`](https://github.com/drakestapleton/omega-proof-ai) — Proof-Grounded Math & Code AI uniting BCG-TR live compiler/Lean-4 decoding (`10.5281/zenodo.24755073`) and the 3-repo Lean 4 proof-understanding suite (`omega-riemann`, `omega-navier-stokes`, `vpvnp_proof_understanding`).

---

## Evidence & Receipts
- [`experiments/phase8_analytic_nt/RECEIPT.md`](experiments/phase8_analytic_nt/RECEIPT.md) — Complete Phase-8 analytic number theory receipt (Open Erdős #302 `< 0.85`, Unconditional $H_2 \le 170,640$ & $H_3 \le 14,529,488$, Lean 4 axiom tables, bit-exact MacBook == Spark parity).
- [`docs/evidence/RECEIPT.md`](docs/evidence/RECEIPT.md) — Hardware-measured NTT big-math, cross-architecture SHA-256 parity, and 28-slice Yang–Mills interval receipt.
- [`docs/evidence/CWE-CVE-SECURITY-RECEIPT.md`](docs/evidence/CWE-CVE-SECURITY-RECEIPT.md) — Fail-closed negative controls (`Trap 1 / exit 101`, slab cap, malformed inputs, inverted interval guard).
- [`docs/evidence/SHA256SUMS.txt`](docs/evidence/SHA256SUMS.txt) — Verified SHA-256 manifest of every tracked file.

## License & Author
- **Author:** M. Drake Stapleton (ORCID [0009-0002-6890-7111](https://orcid.org/0009-0002-6890-7111))
- **License:** `Apache-2.0 WITH LLVM-exception` (see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
