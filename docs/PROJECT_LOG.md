# Project Log: Milestones

A structured record of what has been completed for ACPKO, aligned with internal team tracking. This serves as both a changelog and a source of truth for features that are implemented versus those still pending in the public repository.

## Suite ownership

- **CEC2020**, run by Srishti (the repository maintainer), including the project structure and all per-algorithm bug fixes logged in Section 3. The PKO implementation (`main.m`, `PKO.m`, `Initialization.m`, `cec20_func.cpp`, and raw results) is uploaded and confirmed in this repository. The other eight competitor algorithms are still to be added (refer to `docs/STRUCTURE.md`).
- **CEC2014** and **CEC2017**, run by teammates Poorva Tehlan and Divya Yadav. The files for both benchmark suites are now integrated into this repository, though the raw competitor data files for CEC2017 are not pre-packaged.

## 1. Algorithm development

- Studied the original PKO in depth; identified and documented 5 structural limitations: uniform random initialisation, frozen crest angle, unbounded fitness ratios, inactive commensalism branch, no stagnation recovery.
- Reviewed 6 published PKO variants for inspiration (see references in `docs/ACPKO.pdf`).
- Designed and implemented **ACPKO with all 7 targeted modifications** (full math in `docs/ALGORITHM.md`):
  1. Tent-chaos initialisation with Gaussian jitter (σ = 0.01) and Opposition-Based Learning
  2. Adaptive crest angle sweep (0 → 2π over iterations, with stochastic perturbation)
  3. Decaying Lévy-flight perturbation in perching (Mantegna algorithm, β = 1.5, scale decays to zero)
  4. Clamped beating rate in hovering (cap at 2.0)
  5. Clamped hunting ability in diving (cap at 2.0)
  6. Adaptive commensalism restart (dead else-branch replaced with global random or best-neighbourhood move)
  7. Cauchy stagnation mutation with quadratic decay (triggered when variance of best-history < 10⁻¹⁴ over 50 iterations)

## 2. Benchmarking infrastructure

- Full MATLAB project (`CEC2020/`) with `algorithms/`, `results/`, and one `main_ALGO.m` per algorithm at the project root.
- CEC2020 function evaluations via `cec20_func.mexw64`.
- **Isolation rule:** each algorithm lives in its own subfolder with its own helper files, to avoid cross-algorithm name collisions.
- Standardised output per algorithm: console log, `.mat` raw scores, `.csv` results, convergence `.png`.
- Parameters fixed across all runs: `dim = 30`, `N = 50`, `MaxIter = 1200`, `runs = 50`, 60,000 FEs.

## 3. Algorithms adapted and run

Every competitor needed some amount of adaptation to a common `(N, MaxIter, LB, UB, Dim, Fobj)` interface before it could be benchmarked fairly:

| Algorithm | What was fixed |
|---|---|
| PKO | Removed stray `toc`; added `+eps` guards against divide-by-zero; pre-allocated `X_1`; cleaned `Initialization.m` |
| ARO | Fully rewritten because the original was hardwired to internal engineering benchmarks; rebuilt to the standard `(N, MaxIter, LB, UB, Dim, Fobj)` interface |
| BKA | Fixed a hardcoded `randi([1,30])` → `randi([1,pop])`; fixed an array-vs-scalar comparison bug in the best-update block; wrote `initialization.m` |
| HO | Removed an in-loop `disp('Iteration...')` call; renamed `T` → `T_val` to stop it shadowing a MATLAB builtin; isolated `levy.m` into its own algorithm folder |
| OOA | Fixed `X(fish_position(k))` → `X(fish_position(k),:)`, as the missing colon was extracting a scalar instead of a row |
| POA | Clean copy, with no bugs found |
| SBOA | Preserved its unique two-argument fitness signature; `main_SBOA.m` passes `@cec20_func` and `f` separately; internal `Levy()` already embedded, no external file needed |
| WO | Wrote `initialization.m`, `levyFlight.m`, and `hal.m` (Halton sequence generator) from scratch |
| ACPKO | Fully implemented (all 7 modifications) and run across all suites |

## 4. Benchmark suites completed

| Suite | Functions | Dim | Runs | Competitors |
|---|---|---|---|---|
| CEC2014 | 30 (F1–F30) | 30 | 50 | PKO + 7 others + ACPKO (9 total) |
| CEC2017 | 29 (F2 excluded per benchmark recommendation) | 30 | 50 | PKO + 6 others + ACPKO (8 total) |
| CEC2020 | 10 (F1–F10) | 10 | 50 | PKO + 7 others + ACPKO (9 total) |

All raw `.mat`, `.csv` results, and convergence `.png` figures saved per algorithm, per suite.

## 5. Results produced

### CEC2014
- Full mean/SD table (9 algorithms × 30 functions), presented in `docs/ACPKO.pdf` Table 1.
- Per-function ranking table, showing an ACPKO mean rank of **4.067 (2nd place)** overall (SBOA is 1st at 2.667, ARO is 3rd at 4.133).
- Wilcoxon rank-sum test (α = 0.05), ACPKO vs. every competitor: +/=/− counts recorded.
- Head-to-head wins: **28/30 vs. BKA**, **18/30 vs. POA**, **17/30 vs. WO**.
- Standout gains: up to ~42% improvement on hybrid functions, where PKO's structural inefficiencies (frozen crest angle, wasted commensalism evaluations) are most exposed.

### CEC2017
- Full mean/SD table (8 algorithms × 29 functions), presented in Table 4.
- Per-function ranking, showing an ACPKO mean rank of **3.448 (2nd place)** (SBOA is 1st at 1.897, ahead of PKO which is 3rd at 3.069).
- ACPKO best-on-function: F6, F9, F13, F14, F15, F18, F19, F23–F27, F29, F30.
- Head-to-head wins: **29/29 vs. BKA**, **23/29 vs. WO**, **22/29 vs. OOA**.

### CEC2020
- Full mean/SD table (9 algorithms × 10 functions), presented in Table 7.
- Head-to-head results: **9/10 wins vs. OOA and HO**; **loses 8/10 vs. SBOA**, which remains the dominant algorithm on this suite.
- Per-function ranking, showing an ACPKO mean rank of **3.600 (3rd place)** (SBOA is 1st at 1.500, ARO is 2nd at 3.100).

### Engineering design problems (12 problems, N = 50, 1200 iterations, 30 runs)

| Problem | Headline |
|---|---|
| Speed Reducer | Matches global optimum, SD = 2.31×10⁻¹², ties PKO and SBOA for best |
| Tension-Compression Spring | Best = 1.2665×10⁻², top-tier stability |
| Pressure Vessel | Mean = 6060.702, SD = 3.013, representing the 2nd-best mean after SBOA |
| Three-Bar Truss | Global optimum every run, SD = 8.48×10⁻⁸ |
| Cantilever Beam | Best = 1.33996, SD = 8.36×10⁻⁶, which is competitive |
| I-Beam Deflection | Machine-precision SD = 8.82×10⁻¹⁸, indicating a saturated problem |
| Tubular Column | SD = 0.000, representing perfect convergence every run |
| Piston Lever | Global optimum every run, SD = 3.62×10⁻¹⁴ (2nd-tightest after PKO) |
| Car Side Impact | Best = 22.8430, mean = 22.9343, which is competitive on this 11-variable problem |
| Welded Beam | Global optimum, SD = 1.66×10⁻⁸, placing it among the most stable |
| Reinforced Concrete Beam | SD = 0.000, achieving perfect convergence every run |

Matches the global optimum as its best value on **9 of 12** problems; SD = 0 or machine-epsilon on **5 of 12**.

## 6. Statistical analysis

- Wilcoxon rank-sum test (α = 0.05) completed for all three CEC suites, ACPKO vs. every competitor pairwise.
- Win/Tie/Loss (+/=/−) counts tabulated for every comparison.
- Per-function ranking tables with mean rank and final placement produced for all three suites.

## 7. Written report

- 14-page paper: Abstract, Introduction, PKO mathematical model review, limitation analysis, ACPKO modifications (biological motivation + mathematical description), experimental setup, engineering results, conclusion.
- 21 tables and all figures formatted and included.
- References to the 7 surveyed PKO-variant papers and the engineering-benchmark source, all cited.

## Repo status vs. this log

While the core algorithm implementations for CEC2014, CEC2017, and CEC2020 are integrated, competitor codebase files and the 12 engineering-design problems mentioned in this log are not included in the repository.

**See [`docs/STRUCTURE.md`](STRUCTURE.md) for the full target directory tree with every missing file/folder marked**, so it can be filled in directly rather than re-derived from this prose. Until then, README.md and ALGORITHM.md describe the integrated files as what is currently present in the repository, and refer to this log for the broader benchmarking scope.
