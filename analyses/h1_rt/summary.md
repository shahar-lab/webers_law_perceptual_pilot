# Analysis Notebook: H1 – RT by emotional intensity (pilot)

**Regression Formula:** `log_rt ~ 0 + valence_level + (0 + valence_level | prolific_id)`
**Date Created:** 2026-12-22

## 1. Hypotheses

- **H1, RT part:** stronger emotional intensity makes choices faster.
- The test uses four steps, each from a weaker to a stronger level:
  - positive pictures: 7 − 6 and 8 − 7;
  - negative pictures: 3 − 4 and 2 − 3.
- Each step is computed draw by draw on the log-RT scale.
- **Supported in this model if all four 90% HDIs lie entirely below 0.**
- H1 as a whole also needs every norm-adherence step above 0 (`analyses/h1_norm_adherence/`).

## 2. Variables

- **Outcome (y):** `log_rt`, the natural log of RT in ms.
- **Predictors (x):** `valence_level`, the normative valence group of the emotional picture, a six-level factor (2, 3, 4, 6, 7, 8).
  - Cell-means coding: each coefficient is one level's mean on the log-ms scale.
  - By-participant random effects for every level, with their correlations.
- **Condition:** left out, because the pilot has only `perception`. The full study adds `condition` (between-subjects) and its interaction with `valence_level`. Step differences are then computed per condition.
- **Family:** Gaussian.
- **Priors:**
  - each level mean ~ normal(7.5, 1), centred near 1.8 s;
  - sigma ~ exponential(1);
  - random-effect SDs ~ exponential(1);
  - random-effect correlations ~ lkj(2).
- **Sampling:** 4 chains × 2000 iterations, 1000 warmup, seed 1234, cmdstanr.
- **Data:** `data/processed/task.csv`, 47 participants and 6,428 trials, after preprocessing exclusions. Missed trials and RT < 150 ms are already removed.

## 3. Findings / Summary

- (Leave this section blank until the model is completely fitted and evaluated).
- Posterior plots are produced via the `visualization` knowledge's posterior routing.
- `output/05_posterior_h1` shows the level means: A in log ms, B as the geometric-mean RT in ms (`exp()` of each draw; lower than the arithmetic mean of raw RTs).
- `output/06_posterior_steps` shows the four step differences: A in log ms (the preregistered test), B in ms (`exp(stronger) - exp(weaker)` within each draw). pd is the same on both scales; B is descriptive only.
