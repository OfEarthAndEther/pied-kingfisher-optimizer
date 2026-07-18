# Repository Structure: What's In, What's Missing

This is the target layout for the full project. Status markers:

- ✅ **In this package**, normalized and ready in the repository
- 🟡 **Add from your local system**, described in the project log, not yet in this package
- ❓ **Inferred name**, where the path or name remains to be confirmed

---

## Normalized Directory Layout

```
.
├── README.md                          ✅  attribution, requirements, usage
├── .gitattributes                     ✅  Git LFS rules for large binary tracking
├── docs/
│   ├── ACPKO.pdf                      ✅  full project report
│   ├── ALGORITHM.md                   ✅  math + biological rationale, all 7 mods
│   ├── RESULTS.md                     ✅  condensed benchmark tables
│   ├── PROJECT_LOG.md                 ✅  milestone log + suite attribution
│   ├── STRUCTURE.md                   ✅  this file (living checklist)
│   └── USAGE.md                       ✅  updated run & build guide
│
├── CEC2014/                           ✅  CEC2014 suite directory
│   ├── PKO.m                          ✅  baseline algorithm
│   ├── ACPKO.m                        ✅  Change 1 + 2 only (ablation)
│   ├── ACPKO2.m                       ✅  Change 1 + 2 + 3 (ablation)
│   ├── Initialization.m               ✅  population initialization
│   ├── main.m                         ✅  experiment driver
│   ├── cec14_func.cpp                 ✅  MEX source code for CEC2014
│   └── raw_data/                      ✅  saved .mat results per algorithm (50 runs)
│       ├── PKO_raw_50runs.mat
│       ├── ARO_raw_50runs.mat
│       ├── BKA_raw_50runs.mat
│       ├── MPKO_raw_50runs.mat
│       ├── OOA_raw_50runs.mat
│       ├── POA_raw_50runs.mat
│       ├── SBOA_raw_50runs.mat
│       └── WO_raw_50runs.mat
│   Missing to match the full 9-algorithm CEC2014 run:
│   ├── ARO.m, BKA.m, HOA.m, OOA.m, POA.m, SBOA.m, WO.m               🟡  the other 7 competitors
│   └── full ACPKO.m (all 7 modifications, not just Changes 1+2+3)     🟡
│
├── CEC2017/                           ✅  CEC2017 suite directory (newly added)
│   ├── cec17_func.cpp                 ✅  MEX source code for CEC2017
│   ├── input_data/                    ✅  shift, rotate, and shuffle txt data files (328 files)
│   ├── PKO.m                          ✅  baseline algorithm
│   ├── ACPKO.m                        ✅  Change 1 + 2 only
│   ├── ACPKO2.m                       ✅  Change 1 + 2 + 3
│   ├── Initialization.m               ✅  population initialization
│   └── main.m                         ✅  driver updated to execute cec17_func
│
├── CEC2020/                           ✅  CEC2020 suite directory (renamed/normalized)
│   ├── cec20_func.cpp                 ✅  CEC2020 MEX source
│   ├── cec20_func.mexw64               ✅  compiled MEX binary (Windows-only)
│   ├── input_data/                     ✅  shift/rotation/shuffle data (~150 files)
│   ├── Initialization.m                ✅  population initialiser
│   ├── main.m                          ✅  driver (hardcoded to run PKO only)
│   ├── PKO.m                           ✅  PKO copy with standard fixes
│   ├── PKO_raw_50runs.mat              ✅  50-run PKO raw scores
│   ├── PKO_CEC2020_results.csv         ✅  Mean/SD CSV summary
│   └── PKO_CEC2020_convergence.png     ✅  10-panel convergence plot
│   Missing to match the full 9-algorithm CEC2020 run:
│   ├── ARO.m + ARO_raw_50runs.mat + ARO_CEC2020_results.csv + ARO_CEC2020_convergence.png   🟡
│   ├── BKA.m + BKA_raw_50runs.mat + BKA_CEC2020_results.csv + BKA_CEC2020_convergence.png   🟡
│   ├── HO.m  + HO_raw_50runs.mat  + HO_CEC2020_results.csv  + HO_CEC2020_convergence.png    🟡
│   ├── OOA.m + OOA_raw_50runs.mat + OOA_CEC2020_results.csv + OOA_CEC2020_convergence.png   🟡
│   ├── POA.m + POA_raw_50runs.mat + POA_CEC2020_results.csv + POA_CEC2020_convergence.png   🟡
│   ├── SBOA.m + SBOA_raw_50runs.mat + SBOA_CEC2020_results.csv + SBOA_CEC2020_convergence.png 🟡
│   ├── WO.m  + WO_raw_50runs.mat  + WO_CEC2020_results.csv  + WO_CEC2020_convergence.png    🟡
│   └── ACPKO.m (full 7-mod version) + ACPKO_raw_50runs.mat + ACPKO_results.csv              🟡
│
└── engineering-problems/                🟡  ❓ 12-problem harness (described in report, missing)
    ├── CostFunction.m                   🟡  static penalty method
    ├── SpeedReducer.m                   🟡  ❓
    └── (11 other engineering problems)  🟡  ❓
```
