# Running the experiments

This repository contains three independent benchmark suites normalized into standard sibling directories: `CEC2014/`, `CEC2017/`, and `CEC2020/`.

---

## 📦 Git Large File Storage (LFS) Note
Large binary assets, such as benchmark datasets (`.mat` files), zipped archives (`.zip`), and compiled binaries (`.mexw64`/`.mexa64`), are configured to be tracked via **Git LFS** per our `.gitattributes` configuration. If cloning this repository, make sure you have Git LFS installed:
```bash
git lfs install
git lfs pull
```

---

## 1. CEC2014 Benchmark Suite (`CEC2014/`)

### Requirements
- **MATLAB** (developed against R2022b; should run on any reasonably recent release).
- **C++ Compiler** compiled as a MEX binary from `cec14_func.cpp`. If you need to compile it yourself, open MATLAB, navigate to `CEC2014/`, and run:
  ```matlab
  mex cec14_func.cpp
  ```

### Running the Full Comparison
Navigate to the `CEC2014/` directory in MATLAB and execute:
```matlab
main
```
`main.m` runs, by default:
- **Algorithms:** PKO, ACPKO, ACPKO2 (ablation variants)
- **Functions:** CEC2014 F1–F30
- **Population:** 50 agents
- **Iterations:** 1000
- **Dimension:** 30
- **Independent runs:** 30 per function per algorithm
Progress is printed per function/run. Results (convergence curves, summary CSV, raw scores, Wilcoxon tests) are written to `CEC2014/Results/`.

### Inspecting Saved Competitor Data
`CEC2014/raw_data/*.mat` contains 50-run raw score matrices for competitor algorithms (ARO, BKA, MPKO, OOA, PKO, POA, SBOA, WO) used to feed the report. Load with:
```matlab
data = load('CEC2014/raw_data/PKO_raw_50runs.mat');
```

---

## 2. CEC2017 Benchmark Suite (`CEC2017/`)

### Requirements & Setup
- **MATLAB** R2021a or later (recommended).
- **Benchmark Data Extraction**: Ensure the `input_data/` folder exists under `CEC2017/` (unpacked from the `input_data.zip` file if not done automatically).
- **C++ Compiler** to compile the benchmark suite from `cec17_func.cpp`. Open MATLAB, navigate to `CEC2017/`, and run:
  ```matlab
  mex -setup C++   % (if not already configured)
  mex cec17_func.cpp -DWINDOWS
  ```
  *(Remove `-DWINDOWS` on macOS/Linux platforms)*

### Running the Comparison
Navigate to the `CEC2017/` directory in MATLAB and execute:
```matlab
main
```
This runs the PKO vs. ACPKO vs. ACPKO2 comparison across all 30 functions. Results are outputted to `CEC2017/Results/`.

---

## 3. CEC2020 Benchmark Suite (`CEC2020/`)

### Requirements & Platform Compatibility Warning
- **Windows compatibility**: The pre-compiled MEX binary `cec20_func.mexw64` is Windows-only.
- **Mac/Linux users**: You **must** recompile the MEX binary from `cec20_func.cpp` before running the experiment:
  ```matlab
  cd CEC2020
  mex cec20_func.cpp
  ```

### Running the Benchmark
Navigate to the `CEC2020/` directory in MATLAB and execute:
```matlab
main
```
Defaults: `dim=30`, `N=50`, `MaxIter=1200` (roughly ~120,000 FEs per run), `runs=50`, 10 functions (F1–F10).

**To run a different algorithm** (`main.m` is currently PKO-specific), edit `main.m` and swap out the three references to `PKO` with your target algorithm (e.g. `ACPKO`).
