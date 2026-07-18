# ACPKO: Benchmark Results

Condensed from `docs/ACPKO.pdf` (Sections 5–7). All runs: 50 independent trials, 60,000 function evaluations, Wilcoxon rank-sum tests at α = 0.05 against each competitor. Full per-function tables (Tables 1–21 in the report) are in the PDF; this page pulls out the numbers you'd actually want when comparing algorithms at a glance.

## CEC2014 (30 functions, 30D)

Competitors: PKO, ARO, BKA, HOA, OOA, POA, SBOA, WO.

| Algorithm | Mean rank | Placement |
|---|---|---|
| SBOA | 2.667 | 1 |
| **ACPKO** | **4.067** | **2** |
| ARO | 4.133 | 3 |
| OOA | 4.167 | 4 |
| PKO | 4.400 | 5 |
| WO | 5.600 | 6 |
| HOA | 5.733 | 7 |
| POA | 6.600 | 8 |
| BKA | 7.633 | 9 |

ACPKO places **2nd of 9** algorithms overall by mean rank on CEC2014, ahead of PKO (5th) despite the raw win count being tied.

- **Raw win count:** ACPKO and PKO tie at 15 function-wins each of 30.
- **Consistency:** ACPKO has lower standard deviation than PKO on 18 of 30 functions.
- **Wilcoxon vs. PKO:** 5 wins, 17 ties, 8 losses. The two algorithms are statistically similar on many unimodal and simple-multimodal functions, but ACPKO pulls ahead on several hybrid ones.
- **Head-to-head wins:** 28/30 vs. BKA, 18/30 vs. POA, 17/30 vs. WO.
- **Standout gains:** up to ~42% improvement on hybrid functions, where PKO's structural inefficiencies (frozen crest angle, wasted commensalism evaluations) are most exposed.
- **Weak spots:** ACPKO trails PKO on a handful of composition functions (F23–F25, F27–F28) where PKO's raw exploitation happens to already sit near the known optimum.

## CEC2017 (29 functions, 30D)

Competitors: PKO, ARO, BKA, OOA, POA, SBOA, WO.

| Algorithm | Mean rank | Placement |
|---|---|---|
| SBOA | 1.897 | 1 |
| **ACPKO** | **3.448** | **2** |
| PKO | 3.069 | 3* |
| ARO | 3.793 | 4 |
| WO | 4.655 | 5 |
| OOA | 5.310 | 6 |
| POA | 6.310 | 7 |
| BKA | 7.517 | 8 |

* Table 5's "Result" row places ACPKO 2nd overall and PKO 3rd, ahead of ARO, as the ranking is by placement rather than raw mean-rank ordering alone.

- **Wilcoxon vs. PKO:** 6 wins, 16 ties, 7 losses.
- **Head-to-head wins:** 29/29 vs. BKA, 23/29 vs. WO, 22/29 vs. OOA.
- **ACPKO wins outright on F6, F9, F13–F15, F18–F19, F23–F27, F29–F30. These wins are concentrated in hybrid (F10–F19) and composition (F20–F30) functions, which are exactly where the adaptive commensalism restart and clamped ratios matter most.
- On unimodal functions (F1, F3) ACPKO trails PKO and SBOA but still beats BKA, OOA, WO.
- Best-overall mean values achieved by ACPKO: F6 (6.002×10²), F9 (9.006×10²), F23 (2.724×10³).

## CEC2020 (10 functions, 10D)

Competitors: PKO, ARO, BKA, HO, OOA, POA, SBOA, WO.

| Algorithm | Mean rank | Placement |
|---|---|---|
| SBOA | 1.500 | 1 |
| ARO | 3.100 | 2 |
| **ACPKO** | **3.600** | **3** |
| PKO | 4.200 | 4 |
| WO | 5.000 | 5 |
| BKA | 5.600 | 6 |
| POA | 5.700 | 7 |
| HO | 6.000 | 8 |
| OOA | 8.200 | 9 |

- **Wilcoxon vs. PKO:** 3 wins, 6 ties, 1 loss.
- **Head-to-head:** 9/10 wins vs. OOA and HO; loses 8/10 vs. SBOA, which remains the dominant algorithm on this suite.
- F4 is a notable outlier: nearly every algorithm (including PKO) converges to machine-precision SD = 0, but ACPKO's mean is fractionally higher (1.904×10³ vs. 1.900×10³) and it loses the Wilcoxon test here. This is the only function where the added stochasticity of ACPKO costs a small amount of precision on an otherwise trivial landscape.

## Engineering design problems (12 problems, 30 runs each)

Competitors: ACPKO, PKO, POA, SBOA, OOA, WO, BKA. Population 50, 1200 iterations, static penalty for constraint violations.

Per the report's own conclusion, ACPKO cleanly matches the known global optimum as its **best** value on **9 of 12** problems: Speed Reducer, Tension-Compression Spring, Pressure Vessel, Three-Bar Truss, I-Beam Deflection, Tubular Column, Piston Lever, Welded Beam, and Reinforced Concrete Beam.

| Problem | ACPKO best | SD |
|---|---|---|
| Speed Reducer | 2994.4245 (tied PKO, SBOA) | 2.31×10⁻¹² |
| Tension-Compression Spring | 1.2665×10⁻² (top tier) | 2.11×10⁻⁵ |
| Pressure Vessel | 6059.714 | 3.01 |
| Three-Bar Truss | 263.8958 | 8.48×10⁻⁸ |
| I-Beam Deflection | 1.307412×10⁻² (machine precision) | 8.82×10⁻¹⁸ |
| Tubular Column | 26.48636 | 0.000 |
| Piston Lever | 8.412698 | 3.62×10⁻¹⁴ |
| Welded Beam | 1.72485 | 1.66×10⁻⁸ |
| Reinforced Concrete Beam | 359.208 | 0.000 |

Five of these reach **zero or machine-epsilon standard deviation** across all 30 runs, specifically the Three-Bar Truss, I-Beam Deflection, Tubular Column, Piston Lever, and Reinforced Concrete Beam. This indicates that ACPKO hits the exact same optimum on every single run.

The remaining three problems land very close to the global optimum in their *best* value but show more run-to-run variance in the *mean*:

| Problem | ACPKO best | ACPKO mean | Note |
|---|---|---|---|
| Gear Train (discrete) | 2.70×10⁻¹² | 2.14×10⁻¹⁰ | Higher mean than SBOA (1.36×10⁻¹¹) and POA (5.91×10⁻¹¹), as the continuous-landscape mechanisms do not fully translate to integer subspaces without a discretization-aware operator. |
| Cantilever Beam | 1.339958 | 1.339970 | Matches optimum to 5 s.f.; SBOA is tighter on mean/SD |
| Car Side Impact (11D) | 22.8430 | 22.9343 | Essentially at the optimum; SBOA and PKO have marginally lower means on this high-dimensional, 10-constraint problem |

## Where to look for the raw numbers

- Full per-function statistical tables: `docs/ACPKO.pdf`, Tables 1, 4, 7 (CEC2014/2017/2020 means & SDs)
- Full per-function rankings: Tables 2, 5, 8
- Full Wilcoxon test matrices: Tables 3, 6, 9
- Engineering-problem tables: Tables 10–21
- Raw `.mat` score files (50 runs × algorithm) for CEC2014: `raw_data/`
- Raw `.mat` score file for CEC2020 PKO run (confirms the Table 7 PKO row exactly): `AI_CEC2020/PKO_raw_50runs.mat`, `AI_CEC2020/PKO_CEC2020_results.csv`
