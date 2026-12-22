# reads: artifacts/01_df.rds · writes: artifacts/02_fit.rds

#### FIT MODEL ####

df <- readRDS(file.path(artifacts_dir, "01_df.rds"))

# Cell-means coding: each b_valence_level* is that level's mean on the log-ms scale.
model_priors <- c(
  prior(normal(7.5, 1), class = "b"),
  prior(exponential(1), class = "sigma"),
  prior(exponential(1), class = "sd"),
  prior(lkj(2),         class = "cor")
)

fit <- brm(
  formula = log_rt ~ 0 + valence_level + (0 + valence_level | prolific_id),
  data    = df,
  family  = gaussian(),
  prior   = model_priors,
  chains  = 4,
  iter    = 2000,
  warmup  = 1000,
  cores   = 4,
  backend = "cmdstanr",
  seed    = 1234
)

saveRDS(fit, file.path(artifacts_dir, "02_fit.rds"))
