# Running the experiments

## Requirements

- MATLAB (developed against R2022b; the original PKO source targets 9.13, should run on any reasonably recent release)
- The CEC2014 benchmark functions compiled as a MEX file from `cec14_func.cpp`, **or** use MATLAB's `mex` to compile it yourself:
  ```matlab
  mex cec14_func.cpp
  ```
  This produces a `cec14_func` MEX binary alongside your `.m` files — `main.m` calls it as `cec14_func(x', f)`.

## Running the full comparison

From the repository root, in MATLAB:

```matlab
main
```

`main.m` runs, by default:

- **Algorithms:** PKO, ACPKO, ACPKO2 (see `docs/ALGORITHM.md` §4 for what each variant implements)
- **Functions:** CEC2014 F1–F30
- **Population:** 50 agents
- **Iterations:** 1000
- **Dimension:** 30 (`LB = -100`, `UB = 100`)
- **Independent runs:** 30 per function per algorithm

Progress is printed per function/run to the console.

### Outputs

Everything lands in `Results/`, created automatically:

```
Results/
├── Convergence_Curves/    # one PNG per function, PKO vs ACPKO vs ACPKO2
├── summary.csv            # (or similarly named) mean/SD per function per algorithm
├── raw_scores.mat         # (NumRuns x NumFuncs) score matrices per algorithm
└── wilcoxon_results.csv   # pairwise Wilcoxon rank-sum test outcomes
```

Check `main.m` directly for the exact output filenames — it writes them near the end of the script.

## Running a single algorithm on a single function

If you just want to test one variant without the full sweep:

```matlab
Popsize      = 50;
Maxiteration = 1000;
Dim          = 30;
LB           = -100;
UB           = 100;
Fobj         = @(x) cec14_func(x', 5);   % e.g. F5

[best_fitness, best_position, convergence_curve] = ACPKO2(Popsize, Maxiteration, LB, UB, Dim, Fobj);

plot(convergence_curve);
xlabel('Iteration'); ylabel('Best fitness'); title('ACPKO2 on F5');
```

Swap `ACPKO2` for `PKO` or `ACPKO` to compare, or point `Fobj` at your own objective function — any of the three optimizers just needs a handle that takes a `1 x Dim` row vector and returns a scalar.

## Reproducing the full paper results (CEC2017/2020/2022 + engineering problems)

The 60,000-FE, 50-run results reported in `docs/ACPKO.pdf` for CEC2017, CEC2020, CEC2022, and the 12 engineering-design problems were produced by a separate full implementation (all 7 modifications, see `docs/ALGORITHM.md` §4) that isn't yet part of this repo's MATLAB source — only the CEC2014 ablation (`PKO.m` / `ACPKO.m` / `ACPKO2.m`) is currently checked in. See the [Roadmap](../README.md#roadmap) for what's left to port.

## Running the CEC2020 suite (`AI_CEC2020/`)

This is a separate, self-contained MATLAB project — different folder, different function signature convention for the objective, its own `Initialization.m`.

```matlab
cd AI_CEC2020
main   % currently hardcoded to run PKO — see below to point it at another algorithm
```

Defaults: `dim=30`, `N=50`, `MaxIter=1200`, `runs=50`, `lb=-100`, `ub=100`, 10 functions (F1–F10). Note the file header's comment that `N x MaxIter x 2 phases ≈ 120,000` FEs per run at these settings — drop `MaxIter` to 600 if you need a strict 60,000-FE budget per run to match the other suites exactly.

**Requires** `cec20_func` compiled for your platform — the checked-in `cec20_func.mexw64` is Windows-only. On Mac/Linux, recompile first:
```matlab
mex cec20_func.cpp
```

**To run a different algorithm** (`main.m` is currently PKO-specific): open `main.m` and swap out the three things named after `PKO`:
1. The function call `PKO(N, MaxIter, lb, ub, dim, fitfun)` → `<ALGO>(N, MaxIter, lb, ub, dim, fitfun)`
2. The saved variable name `PKO_raw` → `<ALGO>_raw`
3. The three output filenames (`PKO_raw_50runs.mat`, `PKO_CEC2020_results.csv`, `PKO_CEC2020_convergence.png`) → `<ALGO>_*`

This matches how the PKO copy was built and is the fastest way to add the other 8 algorithms — see `docs/STRUCTURE.md` for the full list still needed.

## Inspecting the saved raw data

`raw_data/*.mat` contains 50-run raw score matrices for competitor algorithms (ARO, BKA, MPKO, OOA, PKO, POA, SBOA, WO) used to produce Tables 1–3 in the report. Load with:

```matlab
data = load('raw_data/PKO_raw_50runs.mat');
```
Inspect the loaded struct's field names (`fieldnames(data)`) to see what's stored — typically a `NumRuns x NumFuncs` score matrix.
