# Analysis Notebook: Sensitivity of H2 (drift) and H3 (sv) to low-adherence images (pilot, LBA)

**Model:** `models/lba_constrained_fixA/` (EMC2 LBA), identical to `analyses/h2_lba_drift/`: same design, priors, sampler and stop criteria.
**Date Created:** 2026-12-22

## 1. Hypotheses

- **H2 (drift rate):** the group-level drift of the tracking accumulator increases with emotional intensity.
  - Steps: 7 − 6 and 8 − 7 (positive pictures); 3 − 4 and 2 − 3 (negative pictures); stronger − weaker, draw by draw.
  - **Met if every step's 90% HDI lies entirely above the ROPE [−0.1, 0.1]** (lower bound > 0.1).
- **H3 (sv):** the group-level drift variability (sv) of the tracking accumulator increases with emotional intensity.
  - The same four steps, on the natural scale: exp() of each log-scale draw, then stronger − weaker. The other accumulator's sv is fixed at 1.
  - **Met if every step's 90% HDI lies entirely above 0** (no ROPE).
- **Sensitivity question:** do the H2 and H3 conclusions change when the images that most participants judged against the norm are removed?

## 2. Variables

- **Data:** `data/processed/task.csv`, perception task, minus every emotional image whose observed norm adherence is below 0.5.
  - In this pilot: 7 images, 326 trials (6,428 → 6,102), 47 participants. The list is in `output/01_excluded_images.md`.
  - The rule selects images on the outcome itself, so this is a sensitivity check, not a replacement for the main analysis.
- **Tracking accumulator:** emotional for valence 6–8, neutral for 2–4.
- **Comparison:** the full-data fit (`analyses/h2_lba_drift/artifacts/02_emc_fit.RData`) against this fit, step by step.
- **Not included:** posterior predictive check (user: check the drift rate and sv only).

## 3. Findings / Summary

- (Leave this section blank until the model is completely fitted and evaluated).
- Outputs: `output/04_steps_comparison.{md,csv}`, `output/05_steps_comparison.{pdf,png}`, `output/03_diagnostic.pdf`.
