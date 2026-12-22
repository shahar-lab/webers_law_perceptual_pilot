rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(brms)
library(bayesplot)
library(posterior)
library(ggdist)
library(patchwork)
library(gridExtra)

project_root  <- here::here()
code_dir      <- file.path(project_root, "analyses", "h1_norm_adherence", "code")
artifacts_dir <- file.path(project_root, "analyses", "h1_norm_adherence", "artifacts")
output_dir    <- file.path(project_root, "analyses", "h1_norm_adherence", "output")
data_path     <- file.path(project_root, "data", "processed")

dir.create(artifacts_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(output_dir,    recursive = TRUE, showWarnings = FALSE)

# Valence group of the emotional picture: 2-4 negative, 6-8 positive.
valence_levels <- c("2", "3", "4", "6", "7", "8")

# Each step goes from a weaker to a stronger emotional intensity.
intensity_steps <- tribble(
  ~step,   ~direction, ~stronger, ~weaker,
  "7 - 6", "positive", "7",       "6",
  "8 - 7", "positive", "8",       "7",
  "3 - 4", "negative", "3",       "4",
  "2 - 3", "negative", "2",       "3"
)

# H1 in this model: every step's 90% HDI lies entirely above 0.
hdi_width           <- 0.90
predicted_direction <- "above"
scale_label         <- "log-odds of a norm-adherent choice"

#### EXECUTE PIPELINE ####

# 1. Prepare the trials: valence_level as a factor, norm_adherent as 0/1.
source(file.path(code_dir, "01_prep_data.R"))

# 2. Fit norm_adherent ~ 0 + valence_level + (0 + valence_level | prolific_id),
#    bernoulli(logit). Saves artifacts/02_fit.rds.
source(file.path(code_dir, "02_fit_model.R"))

# 3. Convergence diagnostics -> output/03_diagnostic.pdf.
source(file.path(code_dir, "03_diagnostics.R"))

# 4. Step differences draw by draw, 90% HDI and pd -> output/04_step_differences.md.
source(file.path(code_dir, "04_step_differences.R"))

# 5. Posterior figure: A level means, B step differences -> output/05_posterior_h1.{pdf,png}.
source(file.path(code_dir, "05_plot_posteriors.R"))
