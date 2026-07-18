# ACPKO: Algorithm Reference

This document walks through the mathematical model of the original PKO, the limitations that motivated ACPKO, and the closed-form update rules for each of ACPKO's seven modifications. It's a condensed, implementation-oriented version of Sections 2–4 of `docs/ACPKO.pdf`; read the PDF for the full derivations, biological grounding, and benchmark methodology.

## 1. Original PKO

### 1.1 Initialisation

```
X(i,j) = LB + (UB - LB) * rand,   i = 1..N,  j = 1..Dim
```

### 1.2 Perching & hovering (exploration)

Both phases share the same base update:

```
X_i(t+1) = X_i(t) + alpha * T * (X_j(t) - X_i(t))
alpha = 2*randn(1, Dim) - 1
```
`j` is a randomly chosen partner agent.

**Perching**, where `T` depends on a crest angle drawn once before the run starts and held fixed thereafter:

```
T = (e - exp(((t-1)/MaxIter)^(1/BF))) * cos(Crest_angles)
Crest_angles = 2*pi*rand     [fixed at initialisation, BF = 8]
```

**Hovering**, where `T` is determined by a relative fitness ratio:

```
beating_rate = rand * (Fitness(j) / Fitness(i))
T = beating_rate - (t^(1/BF) / MaxIter^(1/BF))
```

### 1.3 Diving (exploitation)

```
o  = exp(-t/MaxIter)^2
b  = X_i(t) + o * randn .* Xbest
HA = rand * (Fitness(i) / Best_fitness)
X_i(t+1) = X_i(t) + HA * o * alpha .* (b - Xbest)
```

### 1.4 Commensalism (local escape)

```
PE = PEmax - (PEmax - PEmin) * (t/MaxIter)     [PEmax = 0.5, PEmin = 0]

X_i(t+1) = X_m(t) + o*alpha.*|X_i(t) - X_n(t)|   if r > 1-PE
         = X_i(t)                                otherwise
```

## 2. Identified limitations

| # | Issue | Root cause |
|---|---|---|
| 3.1 | Uneven initial coverage | Pure uniform random placement leaves regions of a high-dimensional search space unsampled |
| 3.2 | Frozen crest angle | `Crest_angles` is drawn once and reused for every iteration; a single poor draw near π/2 suppresses perching for the entire run |
| 3.3 | Unbounded fitness ratios | `beating_rate` and `HA` diverge as `Fitness(i) → 0`, or before `Best_fitness` is well established, throwing agents outside the search bounds |
| 3.4 | Inactive commensalism branch | The else-branch just returns `X_i(t)` unchanged but still consumes an evaluation; this branch fires with probability rising from 50% → 100% as `t → MaxIter` |
| 3.5 | No stagnation recovery | Nothing detects convergence to a deceptive local optimum; the algorithm continues to expend the remaining budget near it |

## 3. ACPKO modifications

### 3.1 Tent-chaos initialisation + Gaussian jitter + OBL

**Rationale.** A kingfisher starts from vantage points it already knows are productive. Chaotic-sequence initialization is the numerical analogue of that prior knowledge, giving more even coverage than pure random placement.

```
Y_{k+1} = 2*Y_k            if 0 <= Y_k <= 0.5
        = 2*(1 - Y_k)      if 0.5 <  Y_k <= 1
```
(A perturbation is injected whenever `|Y_k - 0.5| < 1e-10` to dodge the tent map's known singularity.)

Gaussian jitter removes directional bias on rotated benchmarks:
```
col = clip(col + 0.01*randn(N,1), 0, 1)
```

Opposition-Based Learning then doubles the candidate set without additional function evaluations. For every agent, its opposite is evaluated, and the better solution is retained:
```
X_opp = (LB + UB) - X_i
X_i <- X_i     if f(X_i) <= f(X_opp)
       X_opp   otherwise
```

### 3.2 Adaptive crest angle

**Rationale.** A perching kingfisher sweeps its scan angle to cover the arc beneath it. This scan is broad early in a hunt and narrows once it locks onto a productive patch.

```
crest_base    = 2*pi * (t / MaxIter)
crest_perturb = 0.1*pi * randn
Crest_angles  = mod(crest_base + crest_perturb, 2*pi)
```
At `t=1`: `cos(Crest_angles) ≈ 1` → max exploration. At `t=MaxIter/2`: `cos ≈ -1` → direction reversal. At `t=MaxIter`: `cos ≈ 1` → fine-tuning.

### 3.3 Decaying Lévy-flight perturbation in perching

**Rationale.** Foraging animals working patchy resources move in Lévy-flight patterns, which consist of many short hops and occasional long jumps to a new area. Mantegna's algorithm (`beta = 1.5`) generates the step:

```
sigma = ( Gamma(1+beta)*sin(pi*beta/2) / (Gamma((1+beta)/2)*beta*2^((beta-1)/2)) ) ^ (1/beta)
u ~ N(0, sigma^2),  v ~ N(0,1)
Levy_step = u / |v|^(1/beta),  clamped to [-5, 5]
```

Added to the perching update with a decaying scale so its influence fades late in the run:
```
levy_scale(t) = 0.01 * (1 - t/MaxIter)
X_1(i) = X(i) + alpha*T*(X(j) - X(i)) + levy_scale * Levy_step * range
```

### 3.4 Clamped beating rate (hovering)

**Rationale.** Wingbeat frequency is bounded by muscle capacity and aerodynamics; the fitness ratio is similarly constrained by a physical ceiling.

```
beating_rate = rand * min(Fitness(j)/Fitness(i), 2.0)
```

### 3.5 Clamped hunting ability (diving)

**Rationale.** Terminal velocity and visual detection range bound how aggressively a kingfisher can dive.

```
HA = min(rand * Fitness(i)/Best_fitness, 2.0)
```

### 3.6 Adaptive commensalism restart

**Rationale.** The original else-branch wastes an evaluation on every non-active commensalism slot. ACPKO turns every one of those evaluations into either a fresh global sample or a guided move toward the current best:

```
X_comm = X_r1 + o*alpha.*|X_i - X_r2|              if rand > (1-PE)
       = LB + rand(1,Dim).*(UB-LB)                 elseif rand > 0.5
       = Xbest + 0.1*o*alpha.*(UB-LB)               otherwise
```

### 3.7 Cauchy stagnation mutation

**Rationale.** A kingfisher that has spent too long at an unproductive perch eventually relocates, sometimes kilometers away.

Trigger: `var(best_history[t-49 : t]) < 1e-14` for 50 consecutive iterations.

```
c = tan(pi * (rand(1,Dim) - 0.5))
cauchy_scale(t) = 0.05 * (1 - t/MaxIter)^2
X_cauchy = Xbest + c .* range .* cauchy_scale(t)
```
The quadratic decay keeps perturbations large enough to escape early local optima but lets them vanish near the end so genuine convergence isn't disrupted.

## 4. Modification → MATLAB source map

All seven modifications were implemented and produced the CEC2014/2017/2020 and engineering-problem results presented in `docs/ACPKO.pdf` (refer to [`docs/PROJECT_LOG.md`](PROJECT_LOG.md) for the build history). The table below describes this repository specifically: the ablation subset (`PKO.m` / `ACPKO.m` / `ACPKO2.m`) currently integrated in `CEC2014/` and `CEC2017/` carries only three of the seven modifications.

| Modification | In this repo's `ACPKO.m` / `ACPKO2.m`? |
|---|---|
| 3.1 Tent-chaos init + OBL | Not in this subset; implemented in the full `CEC2020/` project, not yet added here |
| 3.2 Adaptive crest angle | ✅ `ACPKO.m`, `ACPKO2.m` (Change 1) |
| 3.3 Lévy-flight perching | Not in this subset; implemented in the full `CEC2020/` project, not yet added here |
| 3.4 Clamped beating rate | ✅ `ACPKO.m`, `ACPKO2.m` (Change 2a) |
| 3.5 Clamped hunting ability | ✅ `ACPKO.m`, `ACPKO2.m` (Change 2b) |
| 3.6 Adaptive commensalism restart | ✅ `ACPKO2.m` only (Change 3) |
| 3.7 Cauchy stagnation mutation | Not in this subset; implemented in the full `CEC2020/` project, not yet added here |

See the [Roadmap section in the main README](../README.md#roadmap) for what's needed to bring the full project into this repo.
