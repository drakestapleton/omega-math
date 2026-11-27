# `omega-math` Hardware Verification, Parity & Benchmark Receipt

- **Status:** `VERIFIED` (`MEASURED_DGX_SPARK_GRACE_X925_CPU16` + `MEASURED_APPLE_SILICON_M2`)
- **Date:** `2026-11-26`
- **Yang–Mills Model Classification:** `CPU_VERIFIED_INTERVAL_MODEL` (discrete 4D $SU(2)$ Wilson lattice strong-coupling interval model aligned with `workspace/yang`; NOT a Clay Millennium continuum proof and NOT a physical GPU run).
- **Hardware Isolation:** Dedicated DGX Spark Cortex-X925 **CPU `16`** (`taskset -c 16`); CPUs `5, 7, 8, 9, 15` untouched; `/dev/nvidia*` and `/dev/aien-gpu` never opened.

---

## 1. Compiler & Binary Provenance

| Subject | Platform | Size (Bytes) | SHA-256 |
|---|---|---:|---|
| Pinned `seed/out/omc` | DGX Spark Linux AArch64 | — | `28fca13d44054e26f78c33d1753fd5c005d08e9144d95985c90bd75b60885072` |
| Built `bin/omega-math` (`ELF 64-bit LSB executable, ARM aarch64, statically linked, not a dynamic executable`) | DGX Spark Linux AArch64 | **`65,380`** (`63.85 KiB` < `64 KiB`) | `b5e071f5997a5042fb87d4883b8572f9f8b2cae6498421b6707cff1254269386` |
| Native `~/.local/bin/omc` (`omc-macos`) | Apple Silicon macOS ARM64 | — | `68a590c37dfb1ec37a183f0032e02db1570db299266f574f65556edfc70feb9c` |
| Built `bin/omega-math-macos` (`Mach-O 64-bit executable arm64`, ad-hoc signed) | Apple Silicon macOS ARM64 | `116,816` | `cac9bb456e155e8dcab80d8fd3a040d24efa20425478453ac8b6a70437cdab0e` |

---

## 2. Independent Oracle Verification (`bench/oracle_verify.py`)

- **DGX Spark CPU 16 (`taskset -c 16 python3 bench/oracle_verify.py ./bin/omega-math --full-1m`):** **`22 / 22 PASS` (`failures=0 status=PASS`)**
- **MacBook M2 (`python3 bench/oracle_verify.py ./bin/omega-math-macos`):** **`19 / 19 PASS` (`failures=0 status=PASS`)**

### Verified Mathematical Digests & Cross-Architecture Parity

| Workload | Exact Digit Count | Independent Oracle Verdict | Spark (`a64linux`) SHA-256 | MacBook (`a64macos`) SHA-256 | Cross-Arch Parity |
|---|---:|---|---|---|---|
| `fib 1,000,000` | `208,988` | `208,988 / 208,988` exact (`0` mismatches) | `aef6e8c19df607aa07940f2abde8460d1b34c18df1a6f46b5fc04dfe9be51706` | `aef6e8c19df607aa07940f2abde8460d1b34c18df1a6f46b5fc04dfe9be51706` | **BIT-EXACT** |
| `fib 10,000,000` | `2,089,877` | `DIGITS`, `FIRST50`, `LAST50`, `MOD_1E9P7=490189494`, `MOD_998244353=374917563` exact | `dee686d8c2407fb7fae2c58f8096d07baa790709d489454691af77d29cf3fb4d` | `dee686d8c2407fb7fae2c58f8096d07baa790709d489454691af77d29cf3fb4d` | **BIT-EXACT** |
| `fib 100,000,000` | `20,898,764` | `DIGITS`, `FIRST50`, `LAST50`, `MOD_1E9P7=908460138`, `MOD_998244353=174079809` exact | `098ac40fa4f909c1162efa97ff10037049ee48befd4bc192d7197c538c2c193c` | `098ac40fa4f909c1162efa97ff10037049ee48befd4bc192d7197c538c2c193c` | **BIT-EXACT** |
| `fib 1,000,000,000` | `208,987,640` | `DIGITS=208987640`, `FIRST50` (200-digit Binet), `LAST50` (mod $10^{50}$ matrix exp), `MOD_1E9P7=21`, `MOD_998244353=990450892` ALL 5/5 EXACT | `ee790ff513e4d66ccf5e59c355c696a323dfd968e30f63d1466fd2fdf68f270f` | *(Spark-only milestone)* | **ORACLE VERIFIED** |
| `pi 10,000` | `10,000` | `10,000 / 10,000` exact (`0` mismatches) | `452304d0e15d9e9fd9b63024212bb571de54b9b9f0aa050481f90530ef0b5c5d` | `452304d0e15d9e9fd9b63024212bb571de54b9b9f0aa050481f90530ef0b5c5d` | **BIT-EXACT** |
| `pi 100,000` | `100,000` | `100,000 / 100,000` exact (`0` mismatches) | `6fba00bd4d732bf518635d1e28e5292c8db6ee4c26285fe43d5ae9d104655cd9` | `6fba00bd4d732bf518635d1e28e5292c8db6ee4c26285fe43d5ae9d104655cd9` | **BIT-EXACT** |
| `pi 1,000,000` | `1,000,000` | `1,000,000 / 1,000,000` exact (`0` mismatches) | `dd382ef6a0c1e8d920fb72f482d74826251ab97709520bc24f913cd8eb5fc839` | `dd382ef6a0c1e8d920fb72f482d74826251ab97709520bc24f913cd8eb5fc839` | **BIT-EXACT** |
| `euler 10,000` | `10,000` | `10,000 / 10,000` exact (`0` mismatches) | `e353f0fde0a8cd0a6c45e2d93527530a2f2ced90170564ff5b85c4a495ce89c0` | `e353f0fde0a8cd0a6c45e2d93527530a2f2ced90170564ff5b85c4a495ce89c0` | **BIT-EXACT** |
| `euler 100,000` | `100,000` | `100,000 / 100,000` exact (`0` mismatches) | `e810dbb99e86a8f1a5ccd591c3e704de4987b4d28ca21e8633065e966dcbd1d9` | `e810dbb99e86a8f1a5ccd591c3e704de4987b4d28ca21e8633065e966dcbd1d9` | **BIT-EXACT** |
| `euler 1,000,000` | `1,000,000` | `1,000,000 / 1,000,000` exact (`0` mismatches) | `3fe3a17684179b014635fa1454f2f956b91b9c3bb2a926bbf7510a5e17ff3baf` | `3fe3a17684179b014635fa1454f2f956b91b9c3bb2a926bbf7510a5e17ff3baf` | **BIT-EXACT** |
| `yang-mills` (28 slices) | `28 rows` | `28 / 28` strictly enclose exact Bessel $I_2/I_1$, $I_3/I_1$, Dobrushin, `m_gap_lo`, `sigma_lo` | `33242e57d5b5d8f46ccdcdca8a4f2615ba2d3f24c76f76ade3d2496b54896a7c` | `33242e57d5b5d8f46ccdcdca8a4f2615ba2d3f24c76f76ade3d2496b54896a7c` | **BIT-EXACT** |

---

## 3. Head-to-Head Benchmark Summary (DGX Spark Cortex-X925 CPU `16`)

Measured via `/usr/bin/time -f "wall=%es|user=%Us|sys=%Ss|maxrss=%MKB" taskset -c 16 ...` (`docs/evidence/spark_cpu16_bench.log`):

| Benchmark | Pure Omega (`om2`, `65,380 B` static ELF) | C11 `gcc -O3` (no GMP, `71,688 B` dynamic ELF) | Python `3.12.3` (`7.48 MiB` + stdlib) | Omega vs Python Speed / RAM | Omega vs C11 Efficiency |
|---|---:|---:|---:|---|---|
| `fib 1,000,000` (`208,988 d`) | `0.05 s` / `1,640 KB` | `0.02 s` / `2,220 KB` | `0.09 s` / `15,516 KB` | **`1.80×` faster / `9.46×` less RAM** | `40.0%` speed / `26%` less RAM |
| `fib 10,000,000` (`2,089,877 d`) | `0.56 s` / `7,360 KB` | `0.19 s` / `8,624 KB` | `1.95 s` / `25,600 KB` | **`3.48×` faster / `3.48×` less RAM** | `33.9%` speed / `15%` less RAM |
| `fib 100,000,000` (`20,898,764 d`) | `10.25 s` / `100,960 KB` | `3.48 s` / `102,224 KB` | `45.40 s` *(compute only)* / `69,364 KB` | **`4.43×` faster** *(even vs compute-only Python)* | `34.0%` speed / `1.2%` less RAM |
| `fib 1,000,000,000` (`208,987,640 d`) | **`107.35 s` / `567,040 KB`** | — | — | Full 208.9M-digit decimal + SHA-256 | Zero heap, zero GMP |
| `pi 10,000` | `0.05 s` / `1,624 KB` | — | `0.01 s` / `14,952 KB` | `9.21×` less RAM | — |
| `pi 100,000` | `0.84 s` / `1,760 KB` | — | `0.18 s` / `16,348 KB` | `9.29×` less RAM | — |
| `pi 1,000,000` | `10.02 s` / `16,000 KB` | — | `6.48 s` / `34,888 KB` | `2.18×` less RAM (`64.7%` of CPython C engine) | — |
| `euler 10,000` | `0.03 s` / `1,632 KB` | — | `0.01 s` / `14,816 KB` | `9.08×` less RAM | — |
| `euler 100,000` | `0.33 s` / `1,640 KB` | — | `0.09 s` / `15,776 KB` | `9.62×` less RAM | — |
| `euler 1,000,000` | `3.61 s` / `13,920 KB` | — | `2.08 s` / `24,960 KB` | `1.79×` less RAM (`57.6%` of CPython C engine) | — |
| `yang-mills` (28 slices) | `0.63 s` / `1,640 KB` | `0.02 s` / `1,640 KB` | `8.06 s` / `10,680 KB` | **`12.79×` faster / `6.51×` less RAM** | Equal `1,640 KB` RSS |

---

## 4. `F(1,000,000,000)` Landmark Proof Record

```text
ENGINE=fib
ALGORITHM=fast_doubling_3prime_montgomery_ntt
N=1000000000
DIGITS=208987640
FIRST50=79523178745546834678293851961971481892555421852343
LAST50=68296198982902073319952559425703172326981560546875
MOD_1E9P7=21
MOD_998244353=990450892
SHA256=ee790ff513e4d66ccf5e59c355c696a323dfd968e30f63d1466fd2fdf68f270f
BENCH|omega_fib_1000000000|wall=107.35s|user=106.92s|sys=0.28s|maxrss=567040KB
```

Independent verification (`5 / 5 PASS`):
- `DIGITS = 208,987,640` matches 200-digit Binet $\lfloor 10^9 \log_{10}\phi - \log_{10}\sqrt{5} \rfloor + 1$.
- `FIRST50` matches all 50 leading decimal digits from 200-digit Binet expansion.
- `LAST50` matches exact $2 \times 2$ matrix exponentiation modulo $10^{50}$.
- `MOD_1E9P7 = 21` and `MOD_998244353 = 990450892` match independent $2 \times 2$ modular matrix exponentiation.

---

## 5. Yang–Mills 28-Slice Pure-Integer Outward-Rounded Table (`CPU_VERIFIED_INTERVAL_MODEL`)

- Arithmetic: pure 64-bit integer outward-rounded intervals (`Q = 2^{30}` dyadic half-angle cosine grid over `2048` $\theta$-cells, `S = 2^{28}` shifted Haar weights over `32` staple-field $r$-boxes covering $r \in [0, 6\beta]$).
- Summary: **`14`** Dobrushin-certified strict positive mass-gap slices (`m_gap_lo > 0`), **`6`** Kotecký–Preiss polymer-expansion slices (`kp_surf_hi < 1` up to $\beta = 0.180$: `0.674649 < 1`), **`8`** `OPEN_CANYON` slices (`0.20 .. 2.50`).
- `TABLE_SHA256`: `33242e57d5b5d8f46ccdcdca8a4f2615ba2d3f24c76f76ade3d2496b54896a7c` (bit-identical on Spark `a64linux` & MacBook `a64macos`).

| `beta` | `u12_lo` | `u12_hi` | `u1_lo` | `u1_hi` | `tv_osc_hi` | `tv_l1_hi` | `cart_w2_hi` | `kp_surf_hi` | `alpha_best_hi` | `m_gap_lo` | `sigma_lo` | `cert_tier` |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| `0.010000` | `0.001192` | `0.003811` | `-0.001626` | `0.001642` | `0.180036` | `0.077157` | `0.103924` | `0.000001` | `0.077157` | `2.561913` | `5.570105` | `T1_TV_OSC` |
| `0.050000` | `0.011171` | `0.013829` | `-0.001542` | `0.001758` | `0.899291` | `0.390144` | `0.519616` | `0.000218` | `0.390144` | `0.941241` | `4.280992` | `T1_TV_OSC` |
| `0.096000` | `0.022639` | `0.025346` | `-0.001282` | `0.002058` | `1.722750` | `0.758818` | `0.997662` | `0.010197` | `0.758818` | `0.275993` | `3.675158` | `T3_CART_W2` |
| `0.125000` | `0.029862` | `0.032601` | `-0.001029` | `0.002337` | `2.238384` | `0.996122` | `1.299039` | `0.054348` | `0.996122` | `0.003886` | `3.423436` | `T2_TV_S3L1` |
| `0.127200` | `0.030409` | `0.033151` | `-0.001006` | `0.002361` | `2.277369` | `1.014280` | `1.321902` | `0.060906` | `1.014280` | `0.000000` | `3.406702` | `T4_KP_CHAR` |
| `0.180000` | `0.043540` | `0.046342` | `-0.000357` | `0.003060` | `3.205491` | `1.456716` | `1.870615` | `0.674649` | `1.456716` | `0.000000` | `3.071719` | `T4_KP_CHAR` |
| `0.200000` | `0.048506` | `0.051331` | `-0.000052` | `0.003385` | `3.552794` | `1.627672` | `2.078462` | `1.525503` | `1.627672` | `0.000000` | `2.969465` | `OPEN_CANYON` |
| `2.300000` | `0.475573` | `0.483009` | `0.162558` | `0.170413` | `17.641737` | `33.258916` | `23.902302` | `999.000000` | `17.641737` | `0.000000` | `0.727720` | `OPEN_CANYON` |
| `2.500000` | `0.503203` | `0.511214` | `0.184270` | `0.192737` | `17.759059` | `38.124923` | `25.980763` | `999.000000` | `17.759059` | `0.000000` | `0.670967` | `OPEN_CANYON` |

*(All 28/28 slices verified against 80-digit Python `Decimal` Bessel $I_2(\beta)/I_1(\beta)$ and $I_3(\beta)/I_1(\beta)$ with `0` enclosure violations.)*
