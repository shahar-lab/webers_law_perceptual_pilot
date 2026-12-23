# Analysis Notebook: Pilot stimulus check – images that behave unlike their valence level

**Date Created:** 2026-12-22

## 1. Purpose

- Find images that behave unlike their group before the main study. This is descriptive: no image is excluded, and no model is fitted.
- Emotional images: does each image's norm adherence match its valence level?
- Neutral images: is any neutral image chosen much more or less often than an average neutral image?

## 2. Method

- **Data:** `data/processed/task.csv`: 47 participants, 6,428 trials, 138 emotional and 138 neutral images. Each image was seen about once per participant (n ≈ 47). Partners are paired at random within category, about 24 different partners per image.
- **Emotional images (`01`):**
  - Adherence = P(norm-adherent choice) on the image's trials, with a 90% Jeffreys interval.
  - **Flagged** if the interval excludes the image's own level mean *and* the image's adherence is closer to another level's mean on the same side, or to 0.5 (behaves like a neutral image).
  - Sides are not compared, because the question ("which is more pleasant?") frames them differently.
  - **Reversed** if the whole interval is below 0.5.
- **Neutral images (`02`):**
  - Residual = chose_neutral minus the mean P(chose neutral) at the trial's valence level, averaged per neutral image, with a 90% normal-approximation interval.
  - **Flagged** if the interval excludes 0.
- With 90% intervals, about 10% of images (about 14 per image type) are flagged by chance alone.

## 3. Findings / Summary

- (Leave this section blank until the results are reviewed).
- Outputs: `output/01_emotional_images.{csv,md}`, `output/02_neutral_images.{csv,md}`, `output/03_image_check.{pdf,png}`.
