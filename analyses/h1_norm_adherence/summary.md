# Analysis Notebook: H1 – norm adherence by emotional intensity (pilot)

**Regression Formula:** `norm_adherent ~ 0 + valence_level + (0 + valence_level | prolific_id)`
**Date Created:** 2026-12-22

## 1. Hypotheses

- **H1, norm-adherence part:** stronger emotional intensity makes the normatively more pleasant choice more likely.
- The test uses four steps, each from a weaker to a stronger level:
  - positive pictures: 7 − 6 and 8 − 7;
  - negative pictures: 3 − 4 and 2 − 3.
- Each step is computed draw by draw on the log-odds scale.
- **Supported in this model if all four 90% HDIs lie entirely above 0.**
- H1 as a whole also needs every RT step below 0 (`analyses/h1_rt/`).

## 2. Variables

- **Outcome (y):** `norm_adherent`. 1 means the participant chose the more positive picture: the emotional picture when it was positive, the neutral one when it was negative.
- **Predictors (x):** `valence_level`, the normative valence group of the emotional picture, a six-level factor (2, 3, 4, 6, 7, 8).
  - Cell-means coding: each coefficient is one level's mean on the log-odds scale.
  - By-participant random effects for every level, with their correlations.
- **Condition:** left out, because the pilot has only `perception`. The full study adds `condition` (between-subjects) and its interaction with `valence_level`. Step differences are then computed per condition.
- **Family:** Bernoulli, logit link.
- **Priors:**
  - each level mean ~ normal(0, 1.5);
  - random-effect SDs ~ exponential(1);
  - random-effect correlations ~ lkj(2).
- **Sampling:** 4 chains × 2000 iterations, 1000 warmup, seed 1234, cmdstanr.
- **Data:** `data/processed/task.csv`, 47 participants and 6,428 trials, after preprocessing exclusions.

## 3. Findings / Summary

- (Leave this section blank until the model is completely fitted and evaluated).
- Posterior plots are produced via the `visualization` knowledge's posterior routing.
- `output/05_posterior_h1` shows the level means: A in log-odds, B as probabilities (`plogis()` of each draw). B is the probability for a participant at the group mean, not the average of participants' probabilities.
- `output/06_posterior_steps` shows the four step differences: A in log-odds (the preregistered test), B in probability units (`plogis(stronger) - plogis(weaker)` within each draw). pd is the same on both scales; B is descriptive only.
