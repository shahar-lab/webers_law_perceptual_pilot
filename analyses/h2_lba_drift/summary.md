# Analysis Notebook: H2 – drift rate as an index of emotional intensity (pilot, LBA)

**Model:** `models/lba_constrained_fixA/` (EMC2 LBA), copied unchanged from `weber-s-law-in-emotions_simulations`. It is the model used by `simulation/lba_constrained_fixA_sample_size_hdi` and `simulation/lba_constrained_fixA_noMAD_T50_recovery`.
**Date Created:** 2026-12-22

## 1. Hypotheses

- **H2:** the group-level mean drift rate (v) of the tracking accumulator grows with emotional intensity. The tracking accumulator is the emotional one on positive trials and the neutral one on negative trials.
- The test uses four steps, computed draw by draw from the group-level posterior:
  - positive: 7 − 6 and 8 − 7;
  - negative: 3 − 4 and 2 − 3.
- **Supported (perception condition) if all four 90% HDIs lie entirely above the ROPE [−0.1, 0.1]**, that is, each HDI's lower bound is above 0.1.
- Pilot: perception only. The full study repeats the test per condition.

## 2. Variables and model

- **Data:** `data/processed/task.csv`, 47 participants and 6,428 trials. Missed trials and RT < 150 ms are already removed; no further trimming.
- **EMC2 columns:**
  - `subjects` = participant, numbered 1–47 (`artifacts/01_subject_key.rds` maps them back to Prolific IDs);
  - `vg` = valence group (2, 3, 4, 6, 7, 8);
  - `R` = emotional or neutral, from `chose_emotional`;
  - `rt` in seconds.
- **Parameters** (17 free):
  - tracking accumulator: its own `v` and `log sv` per valence group;
  - non-tracking accumulator: one `v` per direction (npos, nneg), with `sv` fixed at 1;
  - `log B` per accumulator, one `log t0`;
  - `A` fixed at 0.4.
- **Priors (group means):**
  - v ~ N(1, 1);
  - log sv ~ N(0, 0.3);
  - log B ~ N(log 1.2, 0.5);
  - log t0 ~ N(log 0.3, 0.4).
- **Sampling:**
  - EMC2 3.5.0, 4 chains, blocked covariance by family (v, sv, B, t0);
  - preburn 150;
  - burn and sample stages each at least 1,500 iterations, extended in steps of 100 until max R-hat < 1.1 (and ESS > 150 in the sample stage) on mu and alpha, at most 1,800 per stage;
  - an unconverged fit is kept and flagged.
- **Outputs:**
  - `03_diagnostic.pdf`: R-hat/ESS table and rank plots for mu and sigma2, pairs plot of the tracking drifts;
  - `04_ppc`: observed vs. predicted choice proportion and RT quantiles per valence group, 100 posterior draws;
  - `05_step_differences`: median, 90% HDI, pd, % above the ROPE;
  - `06_posterior_h2`: A tracking drifts, B steps with the ROPE band.

## 3. Findings / Summary

- (Leave this section blank until the model is completely fitted and evaluated).
- Posterior plots are produced via the `visualization` knowledge's posterior routing.
- Exploratory, not preregistered: `output/07_posterior_sv` and `output/07_sv_steps` show the tracking accumulator's sv per valence level (natural scale, `exp()` of each draw; the other accumulator's sv is fixed at 1) and its steps (stronger - weaker). HDI and pd only; no ROPE was set for sv.
- `output/08_sv_by_valence` is a simpler view of the same sv, made at the PI's request: one black point per valence level (posterior median, natural scale), connected by a line, with no intervals.
