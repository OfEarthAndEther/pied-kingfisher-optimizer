# Repository Structure — What's In, What's Missing

This is the target layout for the full project, assembled from `docs/PROJECT_LOG.md`. Status markers:

- ✅ **In this package** — ready to drop into the repo as-is
- 🟡 **Add from your local system** — described in the project log, not yet in this package
- ❓ **Inferred name** — the log confirms this exists, but not its exact filename/path; adjust to match what's actually on your machine

Suite ownership, per your note: **you ran CEC2020**; teammates ran CEC2014 and CEC2017. Attribution is noted per suite below and in `docs/PROJECT_LOG.md`.

```
.
├── README.md                          ✅
├── docs/
│   ├── ACPKO.pdf                      ✅  full project report
│   ├── ALGORITHM.md                   ✅  math + biological rationale, all 7 mods
│   ├── RESULTS.md                     ✅  condensed benchmark tables
│   ├── PROJECT_LOG.md                 ✅  milestone log + suite attribution
│   ├── STRUCTURE.md                   ✅  this file
│   └── USAGE.md                       ✅  how to run the MATLAB experiments
│
├── CEC2014/                           🟡  ❓ folder name inferred — teammate-run suite
│   ├── (currently the loose files below, at repo root — consider moving them here)
│   ├── PKO.m                          ✅  (currently at repo root, not in a CEC2014/ folder)
│   ├── ACPKO.m                        ✅  (Changes 1 + 2 only — see docs/ALGORITHM.md §4)
│   ├── ACPKO2.m                       ✅  (Changes 1 + 2 + 3)
│   ├── Initialization.m               ✅
│   ├── main.m                         ✅  driver: PKO vs ACPKO vs ACPKO2, F1–F30, 30 runs
│   ├── cec14_func.cpp                 ✅  CEC2014 MEX source
│   └── raw_data/                      ✅  50-run raw scores, competitors used in Table 1–3
│       ├── PKO_raw_50runs.mat
│       ├── ARO_raw_50runs.mat
│       ├── BKA_raw_50runs.mat
│       ├── MPKO_raw_50runs.mat
│       ├── OOA_raw_50runs.mat
│       ├── POA_raw_50runs.mat
│       ├── SBOA_raw_50runs.mat
│       └── WO_raw_50runs.mat
│   Missing to match the full 9-algorithm CEC2014 run (Tables 1–3, 21 tables total):
│   ├── ARO.m, BKA.m, HOA.m, OOA.m, POA.m, SBOA.m, WO.m               🟡  the other 7 competitors
│   ├── full ACPKO.m (all 7 modifications, not just Changes 1+2+3)     🟡
│   └── results/ (summary.csv, wilcoxon_results.csv, convergence PNGs) 🟡
│
├── CEC2017/                            🟡  ❓ teammate-run suite — nothing uploaded yet
│   ├── main_CEC2017.m (or similar)     🟡  ❓
│   ├── cec17_func.* (MEX source)       🟡  ❓
│   ├── per-algorithm .m files          🟡  ❓  (PKO, ARO, BKA, OOA, POA, SBOA, WO, ACPKO)
│   ├── raw_data/*.mat                  🟡
│   └── results/ (csv, png)             🟡
│
├── AI_CEC2020/                         ✅  uploaded — confirmed structure, flat per-algorithm layout
│   ├── cec20_func.cpp                  ✅  CEC2020 MEX source
│   ├── cec20_func.mexw64               ✅  compiled MEX binary (Windows only — see note below)
│   ├── input_data/                     ✅  shift/rotation/shuffle data required by cec20_func (~150 files)
│   ├── Initialization.m                ✅  shared population initialiser (scalar or per-variable bounds)
│   ├── main.m                          ✅  driver — currently hardcoded to run PKO only (see note below)
│   ├── PKO.m                           ✅  PKO with the fixes from PROJECT_LOG §3 (+eps guards, X_1 pre-allocated)
│   ├── PKO_raw_50runs.mat              ✅  50-run raw scores (feeds Table 7)
│   ├── PKO_CEC2020_results.csv         ✅  per-function Mean/SD summary
│   └── PKO_CEC2020_convergence.png     ✅  10-panel convergence plot
│
│   The actual project turned out simpler than originally guessed: no `algorithms/` subfolder
│   and no per-algorithm `main_ALGO.m` — instead each algorithm gets its own copy of `main.m`
│   with the algorithm name swapped in (function call + output filenames). Only the PKO copy
│   has been uploaded so far. Still to add, following the exact same pattern:
│
│   ├── ARO.m + ARO_raw_50runs.mat + ARO_CEC2020_results.csv + ARO_CEC2020_convergence.png   🟡
│   ├── BKA.m + BKA_raw_50runs.mat + BKA_CEC2020_results.csv + BKA_CEC2020_convergence.png   🟡
│   ├── HO.m  + HO_raw_50runs.mat  + HO_CEC2020_results.csv  + HO_CEC2020_convergence.png    🟡
│   ├── OOA.m + OOA_raw_50runs.mat + OOA_CEC2020_results.csv + OOA_CEC2020_convergence.png   🟡
│   ├── POA.m + POA_raw_50runs.mat + POA_CEC2020_results.csv + POA_CEC2020_convergence.png   🟡
│   ├── SBOA.m + SBOA_raw_50runs.mat + SBOA_CEC2020_results.csv + SBOA_CEC2020_convergence.png 🟡
│   ├── WO.m  + WO_raw_50runs.mat  + WO_CEC2020_results.csv  + WO_CEC2020_convergence.png    🟡
│   └── ACPKO.m (full 7-mod version) + ACPKO_raw_50runs.mat + ACPKO_CEC2020_results.csv + ACPKO_CEC2020_convergence.png  🟡
│
└── engineering-problems/                🟡  ❓ 12-problem harness (Tables 10–21)
    ├── CostFunction.m                   🟡  static penalty method
    ├── SpeedReducer.m                   🟡  ❓
    ├── TensionSpring.m                  🟡  ❓
    ├── PressureVessel.m                 🟡  ❓
    ├── ThreeBarTruss.m                  🟡  ❓
    ├── GearTrain.m                      🟡  ❓
    ├── CantileverBeam.m                 🟡  ❓
    ├── IBeamDeflection.m                🟡  ❓
    ├── TubularColumn.m                  🟡  ❓
    ├── PistonLever.m                    🟡  ❓
    ├── CarSideImpact.m                  🟡  ❓
    ├── WeldedBeam.m                     🟡  ❓
    └── ReinforcedConcreteBeam.m         🟡  ❓
```

## Priority order for filling this in

If you're adding things incrementally rather than all at once, this order gets the repo to "matches the report" fastest:

1. ~~`AI_CEC2020/`~~ — ✅ done, PKO copy uploaded and confirmed. Still need the other 8 algorithm copies (ARO, BKA, HO, OOA, POA, SBOA, WO, ACPKO) following the exact same `main.m` + `<ALGO>.m` + `<ALGO>_*` output-file pattern.
2. **Full 7-modification `ACPKO.m`** — right now the repo only has the Change-1/2/3 ablation subset; the single most-referenced file across all the docs is the complete version. This is also the `ACPKO.m` that belongs in the `AI_CEC2020/` folder above.
3. **Engineering-problems harness** — `docs/RESULTS.md` cites all 12 problems by name; none of the code for them is in the repo yet.
4. **CEC2014 competitors + full results/** — you already have the raw `.mat` files; the per-algorithm `.m` sources and the `results/` outputs (CSV, PNG, Wilcoxon tables) are what's missing.
5. **CEC2017** — ask your teammate who ran it for their folder; naming above is a best guess from the project log, not confirmed.

## Platform note

`cec20_func.mexw64` is a **Windows-only** compiled MEX binary. If anyone on the team runs macOS/Linux, they'll need to recompile from `cec20_func.cpp` (`mex cec20_func.cpp`) to get a `.mexa64` (Linux) or `.mexmaci64` (Mac) binary locally — the `.mexw64` won't load there.

## Notes on the ❓ items

Anything marked ❓ is inferred from `docs/PROJECT_LOG.md`'s prose description (e.g. "one `main_ALGO.m` per algorithm at root") rather than confirmed from an actual file listing. When you add these, rename freely to match what you and your teammates actually called things — just update the paths in `README.md`, `docs/ALGORITHM.md`, and `docs/USAGE.md` to match so the docs don't drift from the real repo.
