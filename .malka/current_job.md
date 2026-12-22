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
