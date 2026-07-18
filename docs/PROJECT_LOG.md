# Project Log — Milestones

A structured record of what's been done on ACPKO, kept close to how the team tracked it internally. Useful as a changelog and as the source of truth for what's implemented vs. still pending in the public repo.

## Suite ownership

- **CEC2020** — run by Srishti (this repo's maintainer), including the `AI_CEC2020/` project structure and all per-algorithm bug fixes logged in §3 below. The PKO copy (`main.m`, `PKO.m`, `Initialization.m`, `cec20_func`, raw results) is uploaded and confirmed in this repo; the other 8 algorithm copies are still to be added — see `docs/STRUCTURE.md`.
- **CEC2014** and **CEC2017** — run by teammates (Poorva Tehlan, Divya Yadav). The CEC2014 files currently in this repo (`PKO.m`/`ACPKO.m`/`ACPKO2.m`/`main.m`) are a subset of that work; the CEC2017 driver and results haven't been added to the repo yet.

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

- Full MATLAB project (`AI_CEC2020/`) with `algorithms/`, `results/`, and one `main_ALGO.m` per algorithm at the project root.
- CEC2020 function evaluations via `cec20_func.mexw64`.
- **Isolation rule:** each algorithm lives in its own subfolder with its own helper files, to avoid cross-algorithm name collisions.
- Standardised output per algorithm: console log, `.mat` raw scores, `.csv` results, convergence `.png`.
- Parameters fixed across all runs: `dim = 30`, `N = 50`, `MaxIter = 1200`, `runs = 50`, 60,000 FEs.

## 3. Algorithms adapted and run

Every competitor needed some amount of adaptation to a common `(N, MaxIter, LB, UB, Dim, Fobj)` interface before it could be benchmarked fairly:

| Algorithm | What was fixed |
|---|---|
| PKO | Removed stray `toc`; added `+eps` guards against divide-by-zero; pre-allocated `X_1`; cleaned `Initialization.m` |
| ARO | Fully rewritten — original was hardwired to internal engineering benchmarks; rebuilt to the standard `(N, MaxIter, LB, UB, Dim, Fobj)` interface |
| BKA | Fixed a hardcoded `randi([1,30])` → `randi([1,pop])`; fixed an array-vs-scalar comparison bug in the best-update block; wrote `initialization.m` |
| HO | Removed an in-loop `disp('Iteration...')` call; renamed `T` → `T_val` to stop it shadowing a MATLAB builtin; isolated `levy.m` into its own algorithm folder |
| OOA | Fixed `X(fish_position(k))` → `X(fish_position(k),:)` — the missing colon was extracting a scalar instead of a row |
| POA | Clean copy — no bugs found |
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
- Full mean/SD table (9 algorithms × 30 functions) — `docs/ACPKO.pdf` Table 1.
- Per-function ranking table — ACPKO mean rank **4.067 → 2nd place** overall (SBOA 1st at 2.667, ARO 3rd at 4.133).
- Wilcoxon rank-sum test (α = 0.05), ACPKO vs. every competitor: +/=/− counts recorded.
- Head-to-head wins: **28/30 vs. BKA**, **18/30 vs. POA**, **17/30 vs. WO**.

### CEC2017
- Full mean/SD table (8 algorithms × 29 functions) — Table 4.
- Per-function ranking — ACPKO mean rank **3.448 → 2nd place** (SBOA 1st at 1.897, ahead of PKO which is 3rd at 3.069).
- ACPKO best-on-function: F6, F9, F13, F14, F15, F18, F19, F23–F27, F29, F30.
- Head-to-head wins: **29/29 vs. BKA**, **23/29 vs. WO**, **22/29 vs. OOA**.

### CEC2020
- Full mean/SD table (9 algorithms × 10 functions) — Table 7.
- Per-function ranking — ACPKO mean rank **3.600 → 3rd place** (SBOA 1st at 1.500, ARO 2nd at 3.100).
- Head-to-head: **9/10 wins vs. OOA and HO**; **loses 8/10 vs. SBOA** — SBOA is the dominant algorithm on this suite.

### Engineering design problems (12 problems, N = 50, 1200 iterations, 30 runs)

| Problem | Headline |
|---|---|
| Speed Reducer | Matches global optimum, SD = 2.31×10⁻¹², ties PKO and SBOA for best |
| Tension-Compression Spring | Best = 1.2665×10⁻², top-tier stability |
| Pressure Vessel | Mean = 6060.702, SD = 3.013 — 2nd-best mean after SBOA |
| Three-Bar Truss | Global optimum every run, SD = 8.48×10⁻⁸ |
| Gear Train | Best = 2.70×10⁻¹² (matches theoretical minimum); some run-to-run variability on this discrete landscape |
| Cantilever Beam | Best = 1.33996, SD = 8.36×10⁻⁶ — competitive |
| I-Beam Deflection | Machine-precision SD = 8.82×10⁻¹⁸ — saturated problem |
| Tubular Column | SD = 0.000 — perfect convergence every run |
| Piston Lever | Global optimum every run, SD = 3.62×10⁻¹⁴ (2nd-tightest after PKO) |
| Car Side Impact | Best = 22.8430, mean = 22.9343 — competitive on this 11-variable problem |
| Welded Beam | Global optimum, SD = 1.66×10⁻⁸ — among the most stable |
| Reinforced Concrete Beam | SD = 0.000 — perfect convergence every run |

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

The MATLAB source currently uploaded/available for this documentation pass (`PKO.m`, `ACPKO.m`, `ACPKO2.m`, `Initialization.m`, `main.m`, `cec14_func.cpp`) covers **only** the CEC2014 ablation study — a staged build-up (Change 1+2, then +Change 3) rather than the full 7-modification ACPKO described above. The complete `AI_CEC2020/` project (per-algorithm folders, all bug fixes listed in §3, CEC2017/CEC2020 runs, and the 12 engineering-design problems) exists per this log but hasn't been added to the files this documentation was built from yet.

**See [`docs/STRUCTURE.md`](STRUCTURE.md) for the full target directory tree with every missing file/folder marked**, so it can be filled in directly rather than re-derived from this prose. Until then, README.md and ALGORITHM.md deliberately describe the CEC2014 subset as what's *in the repo*, and point here for the full scope of what's been *done*.
