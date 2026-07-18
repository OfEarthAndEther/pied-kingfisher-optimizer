# ACPKO — Adaptive Crest Pied Kingfisher Optimizer

An adaptive, bio-inspired enhancement of the **Pied Kingfisher Optimizer (PKO)**, developed as an Artificial Intelligence project.

PKO models the multi-phase hunting strategy of the pied kingfisher (_Ceryle rudis_) — perching, hovering, diving, and cooperative foraging with Eurasian otters. ACPKO keeps that biological metaphor intact but fixes several structural weak points in the original formulation: a frozen crest angle, unbounded fitness-ratio terms, a commensalism phase that silently wastes evaluations, and a lack of any stagnation-recovery mechanism.

Full write-up: [`docs/ACPKO.pdf`](docs/ACPKO.pdf) (project report, CEC2014/2017/2020/2022 + 12 engineering-design benchmarks).

---

## Why PKO needed fixing

The original PKO has four known weak points, detailed in [`docs/ALGORITHM.md`](docs/ALGORITHM.md):

| Limitation                                  | Effect                                                                                      |
| ------------------------------------------- | ------------------------------------------------------------------------------------------- |
| Purely random initialisation                | Sparse, uneven population coverage in high dimensions                                       |
| Crest angle fixed once at t=0               | Can suppress perching-phase exploration for an entire run if the random draw lands near π/2 |
| Unbounded fitness ratios in hovering/diving | Numerical blow-up as `Fitness(i) → 0`                                                       |
| Commensalism else-branch is a no-op         | Up to ~50–100% of late-run commensalism evaluations produce zero information gain           |
| No stagnation detection                     | Population can collapse onto a deceptive local optimum and stall for the rest of the budget |

## What ACPKO changes

Seven modifications, each with a biological rationale and a closed-form update rule (see [`docs/ALGORITHM.md`](docs/ALGORITHM.md) for the full derivations):

1. **Tent-chaos initialisation + Gaussian jitter + Opposition-Based Learning (OBL)** — better initial coverage than uniform random placement.
2. **Adaptive crest angle** — sweeps linearly `0 → 2π` over the run instead of being frozen at a single random draw.
3. **Decaying Lévy-flight perturbation in perching** — Mantegna-algorithm steps layered onto the perching update, scaled down as the run progresses.
4. **Clamped beating rate** (hovering) — `min(rand · Fitness(j)/Fitness(i), 2.0)`.
5. **Clamped hunting ability** (diving) — `min(rand · Fitness(i)/Best_fitness, 2.0)`.
6. **Adaptive commensalism restart** — replaces the idle else-branch with a global random restart or a guided perturbation near the current best.
7. **Cauchy stagnation mutation** — triggers when `var(best_history[t-49:t]) < 1e-14` for 50 consecutive iterations, applying a decaying Cauchy-distributed jump to escape the local optimum.

## What's actually in this repository

This repo currently ships a **staged ablation implementation** in MATLAB, built to isolate the effect of individual modifications rather than run the full 7-change algorithm end-to-end:

| File               | Implements                                                                            |
| ------------------ | ------------------------------------------------------------------------------------- |
| `PKO.m`            | Baseline PKO, unmodified, as published                                                |
| `ACPKO.m`          | Change 2 (adaptive crest angle) + Change 4/5 (clamped beating rate & hunting ability) |
| `ACPKO2.m`         | Everything in `ACPKO.m` **plus** Change 6 (adaptive commensalism restart)             |
| `Initialization.m` | Shared uniform-random population initialiser used by all three variants above         |
| `main.m`           | Experiment runner — PKO vs. ACPKO vs. ACPKO2 on CEC2014 (F1–F30)                      |
| `cec14_func.cpp`   | CEC2014 benchmark function suite (MEX source)                                         |

All seven modifications **were** implemented and benchmarked — across CEC2014, CEC2017, CEC2020, and the 12 engineering-design problems in `docs/ACPKO.pdf` — as part of a larger `AI_CEC2020/` MATLAB project (per-algorithm folders, bug-fixed competitor implementations, standardised output pipeline). See [`docs/PROJECT_LOG.md`](docs/PROJECT_LOG.md) for the full build history. That project isn't part of the files this repo was built from yet — the CEC2014 subset above is what's currently checked in. [Roadmap](#roadmap) tracks getting the rest added.

## Repository structure

This is what's included in this documentation package. **The full target layout — everything still to be added, and where it goes — is in [`docs/STRUCTURE.md`](docs/STRUCTURE.md).**

```
.
├── README.md
├── docs/
│   ├── ACPKO.pdf           # full project report
│   ├── ALGORITHM.md        # math + biological rationale for every modification
│   ├── RESULTS.md          # condensed benchmark tables and headline numbers
│   ├── PROJECT_LOG.md      # milestone-by-milestone build history + suite ownership
│   ├── STRUCTURE.md        # full target tree : what's missing and where it goes
│   └── USAGE.md            # how to run the MATLAB experiments
├── PKO.m                   # baseline algorithm
├── ACPKO.m                 # CEC2014 subset: crest angle + clamping (Changes 1+2)
├── ACPKO2.m                # + adaptive commensalism restart (Changes 1+2+3)
├── Initialization.m
├── main.m                  # experiment driver (CEC2014, 30 runs)
├── cec14_func.cpp           # CEC2014 benchmark suite
├── raw_data/                # saved .mat results per algorithm (50 runs each)
│   ├── PKO_raw_50runs.mat
│   ├── ARO_raw_50runs.mat
│   ├── BKA_raw_50runs.mat
│   ├── MPKO_raw_50runs.mat
│   ├── OOA_raw_50runs.mat
│   ├── POA_raw_50runs.mat
│   ├── SBOA_raw_50runs.mat
│   └── WO_raw_50runs.mat
└── AI_CEC2020/              # CEC2020 suite (separate project) : PKO copy only so far
    ├── cec20_func.cpp / .mexw64
    ├── input_data/           # ~150 shift/rotation/shuffle data files required by cec20_func
    ├── Initialization.m
    ├── main.m
    ├── PKO.m
    ├── PKO_raw_50runs.mat
    ├── PKO_CEC2020_results.csv
    └── PKO_CEC2020_convergence.png
```

Not yet in this package: the CEC2017 driver and results (teammate-run), the full 7-modification `ACPKO.m`, the 12-problem engineering harness, and the other 8 algorithms' copies inside `AI_CEC2020/`. All tracked with exact expected paths in `docs/STRUCTURE.md`.

## Headline results

Evaluated over 50 independent runs / 60,000 function evaluations across CEC2014, CEC2017, and CEC2020:

- **CEC2017 (30D):** ACPKO places **2nd of 8** algorithms by mean rank (3.448), behind SBOA (1.897) and ahead of PKO (3.069).
- **CEC2014 (30D):** ties PKO 15–15 on raw wins but achieves lower standard deviation on 18/30 functions, with up to **42% gains on hybrid functions**.
- **Engineering design (12 problems):** matches the known global optimum as its best value on **9 of 12** problems, with machine-precision repeatability (SD ≈ 0) on 5 of them (Three-Bar Truss, I-Beam Deflection, Tubular Column, Piston Lever, Reinforced Concrete Beam).

Full tables in [`docs/RESULTS.md`](docs/RESULTS.md).

## Getting Started

### Requirements

- **MATLAB** R2021a or later (recommended)
- **C++ Compiler** (for MEX compilation, e.g., MSVC, GCC, or Clang) if compiling benchmark suites from source.

### Running the Algorithm

1. **Clone the repository:**

   ```bash
   git clone https://github.com/<your-username>/ACPKO.git
   ```

   _(Replace `<your-username>` with your actual GitHub username)_

2. **Navigate and Setup:**
   Open MATLAB and navigate to the project directory. If the MEX files are not yet compiled for your system, you can compile the CEC2014 benchmark suite using the MATLAB command:

   ```matlab
   mex cec14_func.cpp
   ```

3. **Execute the Experiment:**
   From the MATLAB command window, run:

   ```matlab
   main
   ```

   The script will execute the benchmark experiments comparing PKO, ACPKO, and ACPKO2 on CEC2014 functions (F1–F30, 30 runs each by default).

4. **Results:**
   Optimization outcomes (convergence curves, summary CSV, raw scores, Wilcoxon tests) are written to the `Results/` directory.

For more details on running specific suites, customization, or analyzing raw data, see [`docs/USAGE.md`](docs/USAGE.md).

## Roadmap

All 7 modifications and the full CEC2014/2017/2020 + engineering-problem benchmarking are already done — see [`docs/PROJECT_LOG.md`](docs/PROJECT_LOG.md). What's left is getting it all into this repo; the exact file-by-file checklist is in [`docs/STRUCTURE.md`](docs/STRUCTURE.md).

## References

The six PKO variants surveyed while designing ACPKO, and the original PKO paper, are listed in `docs/ACPKO.pdf` (Section: References).

## Author

**Srishti**
B.Tech Computer Science Artificial Intelligence (CSAI)
Netaji Subhas University of Technology (NSUT)

## License

This project is released for academic and research purposes.
