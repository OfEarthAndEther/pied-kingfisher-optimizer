# ACPKO : Adaptive Crest Pied Kingfisher Optimizer

PKO models the multi-phase hunting strategy of the pied kingfisher (*Ceryle rudis*), which includes perching, hovering, diving, and cooperative foraging with Eurasian otters. ACPKO keeps that biological metaphor intact but fixes several structural weak points in the original formulation: a frozen crest angle, unbounded fitness-ratio terms, a commensalism phase that silently wastes evaluations, and a lack of any stagnation-recovery mechanism.

Full write-up: [`docs/ACPKO.pdf`](docs/ACPKO.pdf) (project report, CEC2014/2017/2020/2022 + 12 engineering-design benchmarks).

---

## Why PKO needed fixing

The original PKO has four known weak points, detailed in [`docs/ALGORITHM.md`](docs/ALGORITHM.md):

| Limitation | Effect |
|---|---|
| Purely random initialisation | Sparse, uneven population coverage in high dimensions |
| Crest angle fixed once at t=0 | Can suppress perching-phase exploration for an entire run if the random draw lands near π/2 |
| Unbounded fitness ratios in hovering/diving | Numerical blow-up as `Fitness(i) → 0` |
| Commensalism else-branch is a no-op | Up to ~50–100% of late-run commensalism evaluations produce zero information gain |
| No stagnation detection | Population can collapse onto a deceptive local optimum and stall for the rest of the budget |

## What ACPKO changes

Seven modifications, each with a biological rationale and a closed-form update rule (see [`docs/ALGORITHM.md`](docs/ALGORITHM.md) for the full derivations):

1. **Tent-chaos initialization + Gaussian jitter + Opposition-Based Learning (OBL)**, providing improved initial coverage compared to uniform random placement.
2. **Adaptive crest angle**, which sweeps linearly `0 → 2π` over the run instead of being frozen at a single random draw.
3. **Decaying Lévy-flight perturbation in perching**, applying Mantegna-algorithm steps layered onto the perching update and scaling them down as the run progresses.
4. **Clamped beating rate** (hovering), defined as `min(rand · Fitness(j)/Fitness(i), 2.0)`.
5. **Clamped hunting ability** (diving), defined as `min(rand · Fitness(i)/Best_fitness, 2.0)`.
6. **Adaptive commensalism restart**, which replaces the idle else-branch with a global random restart or a guided perturbation near the current best.
7. **Cauchy stagnation mutation**, which triggers when `var(best_history[t-49:t]) < 1e-14` for 50 consecutive iterations, applying a decaying Cauchy-distributed jump to escape the local optimum.

## What's actually in this repository

This repository normalizes the codebases and benchmark suites into three sibling directories:

1. **`CEC2014/`**, which contains a staged ablation implementation to isolate the effects of individual modifications:
   - `PKO.m`: Baseline PKO, unmodified, as published.
   - `ACPKO.m`: Change 2 (adaptive crest angle) + Change 4/5 (clamped beating rate & hunting ability).
   - `ACPKO2.m`: Everything in `ACPKO.m` **plus** Change 6 (adaptive commensalism restart).
   - `Initialization.m`: Shared uniform-random population initialiser.
   - `main.m`: Experiment runner comparing PKO, ACPKO, and ACPKO2 on CEC2014 (F1–F30).
   - `cec14_func.cpp`: CEC2014 benchmark function suite (MEX source).
   - `raw_data/`: Saved `.mat` results per algorithm (50 runs each).
2. **`CEC2017/`**, representing the newly added CEC2017 test suite:
   - `cec17_func.cpp`: MEX source code for CEC2017.
   - `input_data/`: Text files containing shift, rotate, and shuffle data.
   - `main.m`: Driver updated to correctly execute `cec17_func`.
   - Algorithm solvers (`PKO.m`, `ACPKO.m`, `ACPKO2.m`, `Initialization.m`).
3. **`CEC2020/`**, a renamed and normalized directory for the CEC2020 benchmark:
   - `cec20_func.cpp` and precompiled Windows MEX binary `cec20_func.mexw64`.
   - `input_data/`: Zipped shift/rotation matrices.
   - `main.m`: Driver executing PKO.

See [`docs/PROJECT_LOG.md`](docs/PROJECT_LOG.md) and [`docs/STRUCTURE.md`](docs/STRUCTURE.md) for the full history and layout.

## Repository structure

```
.
├── README.md
├── .gitattributes          # Git LFS tracking rules
├── docs/
│   ├── ACPKO.pdf           # full project report
│   ├── ALGORITHM.md        # math + biological rationale for every modification
│   ├── RESULTS.md          # condensed benchmark tables and headline numbers
│   ├── PROJECT_LOG.md      # milestone-by-milestone build history
│   ├── STRUCTURE.md        # living checklist of file status
│   └── USAGE.md            # run and build instructions
│
├── CEC2014/                # CEC2014 ablation directory
├── CEC2017/                # CEC2017 suite directory
└── CEC2020/                # CEC2020 suite directory
```

## Headline results

Evaluated over 50 independent runs / 60,000 function evaluations across CEC2014, CEC2017, and CEC2020:

- **CEC2017 (30D):** ACPKO places **2nd of 8** algorithms by mean rank (3.448), behind SBOA (1.897) and ahead of PKO (3.069).
- **CEC2014 (30D):** ties PKO 15–15 on raw wins but achieves lower standard deviation on 18/30 functions, with up to **42% gains on hybrid functions**.
- **Engineering design (12 problems):** matches the known global optimum as its best value on **9 of 12** problems, with machine-precision repeatability (SD ≈ 0) on 5 of them.

Full tables in [`docs/RESULTS.md`](docs/RESULTS.md).

## Getting Started

### Requirements

- **MATLAB** R2021a or later (recommended)
- **C++ Compiler** (for MEX compilation, e.g., MSVC, GCC, or Clang) if compiling benchmark suites from source.
- **Git LFS** (needed to retrieve large `.mat` results and `.zip` archives):
  ```bash
  git lfs install
  git lfs pull
  ```

### Running the Algorithm

1. **Clone the repository:**
   ```bash
   git clone https://github.com/OfEarthAndEther/pied-kingfisher-optimizer.git
   ```

2. **Navigate and Compile:**
   Open MATLAB and navigate to the directory of the suite you wish to run (e.g. `CEC2014/` or `CEC2017/`).
   If the MEX binaries are not yet compiled for your operating system, compile the benchmark suite:
   ```matlab
   % Within MATLAB in the respective suite directory:
   mex cec14_func.cpp      % (for CEC2014)
   % or
   mex cec17_func.cpp -DWINDOWS   % (for CEC2017, omit -DWINDOWS on macOS/Linux)
   ```

3. **Execute the Experiment:**
   Run the experiment driver:
   ```matlab
   main
   ```

For more details on customization, running specific suites, or analyzing raw data, see [`docs/USAGE.md`](docs/USAGE.md).

## Roadmap

All seven modifications and the full CEC2014/2017/2020 and engineering-problem benchmarking are complete (refer to [`docs/PROJECT_LOG.md`](docs/PROJECT_LOG.md)). The remaining tasks involve integrating the rest of the files, with the file-by-file checklist detailed in [`docs/STRUCTURE.md`](docs/STRUCTURE.md).

## References

The six PKO variants surveyed while designing ACPKO, and the original PKO paper, are listed in `docs/ACPKO.pdf` (Section: References).

## Author

**Srishti**
B.Tech Computer Science Artificial Intelligence (CSAI)
Netaji Subhas University of Technology (NSUT)

## License

This project is released for academic and research purposes.
