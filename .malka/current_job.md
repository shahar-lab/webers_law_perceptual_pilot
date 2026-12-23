Job Card
JOB
H1 (pilot): Bayesian hierarchical logistic regression of norm adherence on valence level, with step differences
FOLDER
analyses/h1_norm_adherence/ (new)
ROUTED READS
- regression/01_sampling_and_priors.md
- regression/02_diagnostics.md
- visualization/plot-types/plot-posterior.md
- visualization/plot-types/plot-posterior.png
- visualization/standards/EXPORT_STANDARD.md
- visualization/standards/COLOR_STANDARD.md
- visualization/standards/PANEL_TAGGING_STANDARD.md
SPECIFICATION
- Data: data/processed/task.csv (47 participants, 6,428 trials)
- Formula: norm_adherent ~ 0 + valence_level + (0 + valence_level | prolific_id); valence_level factor (2, 3, 4, 6, 7, 8); cell-means coding
- Condition omitted (pilot: perception only); full study adds condition and its interaction
- Family: bernoulli(logit)
- Priors: b ~ normal(0, 1.5); sd ~ exponential(1); cor ~ lkj(2)
- Sampling: 4 chains, 2000 iter, 1000 warmup, seed 1234, cmdstanr
- Effects: step differences 7-6, 8-7, 3-4, 2-3, draw by draw, on the log-odds scale; 90% HDI; pd
- H1 criterion (this model): all four 90% HDIs entirely above 0
- Figure: two panels — A six level means (non-effect), B four step differences (effect, zero line)

Job Card
JOB
H1 (pilot): Bayesian hierarchical linear regression of log RT on valence level, with step differences
FOLDER
analyses/h1_rt/ (new)
ROUTED READS
- (same as above)
SPECIFICATION
- Data: data/processed/task.csv (47 participants, 6,428 trials)
- Formula: log_rt ~ 0 + valence_level + (0 + valence_level | prolific_id); log_rt = log(rt in ms); cell-means coding
- Condition omitted (pilot: perception only)
- Family: gaussian
- Priors: b ~ normal(7.5, 1); sigma ~ exponential(1); sd ~ exponential(1); cor ~ lkj(2)
- Sampling: 4 chains, 2000 iter, 1000 warmup, seed 1234, cmdstanr
- Effects: step differences 7-6, 8-7, 3-4, 2-3 on the log-RT scale; 90% HDI; pd
- H1 criterion (this model): all four 90% HDIs entirely below 0
- Figure: two panels — A six level means, B four step differences

Job Card
JOB
H2 (pilot, perception): LBA (EMC2) group-level drift steps of the tracking accumulator vs ROPE
FOLDER
analyses/h2_lba_drift/ (new); models/lba_constrained_fixA/ (copied unchanged from the simulation repo)
ROUTED READS
- visualization/plot-types/plot-posterior.md
- visualization/standards/EXPORT_STANDARD.md, COLOR_STANDARD.md, PANEL_TAGGING_STANDARD.md
- regression/02_diagnostics.md (adapted to EMC2)
SPECIFICATION
- Model: lba_constrained_fixA (user: the model that recovered well, noMAD_T50 recovery)
- Data: data/processed/task.csv; subjects 1..47, vg, R (emotional/neutral from chose_emotional), rt in s; no extra trimming
- Priors and sampler exactly as the simulation (4 chains, blocked, stop criteria, max_tries 18, step 100)
- Steps: v_cellvt7-v_cellvt6, v_cellvt8-v_cellvt7, v_cellvt3-v_cellvt4, v_cellvt2-v_cellvt3; 90% HDI
- ROPE [-0.1, 0.1]; H2 met if every HDI lower bound > 0.1
- Posterior predictive check: yes
- Figure: A six tracking drifts, B four steps with ROPE band

Job Card
JOB
Pilot stimulus check: image-level norm adherence and RT, flag images that behave unlike their valence level
FOLDER
analyses/pilot_stimulus_check/ (new)
SPECIFICATION
- Data: data/processed/task.csv (47 participants, 6,428 trials; 138 emotional, 138 neutral images, random within-category pairing)
- Emotional images: n, adherence with Jeffreys 90% interval, median RT, per image
- Flag (ASSUMED, descriptive, nothing excluded): the image's 90% interval excludes its own level's mean AND its adherence is closest to another level's mean on the same side (sides not compared: framing)
- Neutral images: P(chose neutral) minus the trial's level mean, averaged per image, 90% interval; flag when it excludes 0
- Chance flags reported (90% intervals over ~138 images)
- Figure: A emotional images by level, B neutral image residuals

Job Card
JOB
Sensitivity (pilot, perception): refit the H2 LBA without images whose observed adherence < 0.5; test H2 (drift) and H3 (sv)
FOLDER
analyses/sensitivity_h2_h3_below50/ (new)
SPECIFICATION
- Data: data/processed/task.csv minus every emotional image with observed adherence < 0.5 (user rule; 7 images, 326 trials)
- Model, priors, sampler, stop criteria: identical to analyses/h2_lba_drift/ (lba_constrained_fixA)
- H2: tracking-drift steps 7-6, 8-7, 3-4, 2-3; 90% HDI; met if every lower bound > 0.1 (ROPE [-0.1, 0.1])
- H3 (user): tracking-sv steps, natural scale (exp of each draw, stronger - weaker); 90% HDI; met if every HDI entirely above 0; no ROPE
- Compare full-data fit (analyses/h2_lba_drift/artifacts/02_emc_fit.RData) with the sensitivity fit: table + figure (A drift steps with ROPE, B sv steps with zero line)
- Diagnostics: R-hat / ESS of group parameters; no posterior predictive check (user: check DR and sv only)
