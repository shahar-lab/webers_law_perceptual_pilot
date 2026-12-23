rm(list = ls())

#### SETUP ####

library(EMC2)
library(here)
library(tidyverse)
library(knitr)
library(posterior)
library(bayesplot)
library(ggdist)
library(patchwork)
library(gridExtra)

project_root  <- here::here()
code_dir      <- file.path(project_root, "analyses", "sensitivity_h2_h3_below50", "code")
artifacts_dir <- file.path(project_root, "analyses", "sensitivity_h2_h3_below50", "artifacts")
output_dir    <- file.path(project_root, "analyses", "sensitivity_h2_h3_below50", "output")
data_path     <- file.path(project_root, "data", "processed")
models_dir    <- file.path(project_root, "models")

dir.create(artifacts_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(output_dir,    recursive = TRUE, showWarnings = FALSE)

# Sensitivity rule (user): drop every emotional image whose observed norm adherence is
# below this value. In this pilot: 7 images, 326 trials.
adherence_cutoff <- 0.5

# Model and sampler: identical to analyses/h2_lba_drift/.
model_name <- "lba_constrained_fixA"
source(file.path(models_dir, model_name, paste0(model_name, "_emc2.R")))
design_fitted     <- get(paste0("design_", model_name))
prior_fitted      <- get(paste0("prior_", model_name))
par_groups_fitted <- get(paste0("par_groups_", model_name))

valence_levels <- c("2", "3", "4", "6", "7", "8")

n_chains      <- 4
step_size     <- 100
max_tries     <- 18       # at most 1800 iterations per stage
stop_criteria <- list(
  preburn = list(iter = 150),
  burn    = list(iter = 1500, max_gd = 1.1, selection = c("mu", "alpha"), omit_mpsrf = TRUE),
  adapt   = list(min_unique = 600),
  sample  = list(iter = 1500, max_gd = 1.1, min_es = 150, selection = c("mu", "alpha"), omit_mpsrf = TRUE))

# Steps of the tracking accumulator, stronger minus weaker intensity (parameter suffix).
intensity_steps <- tribble(
  ~step,   ~direction, ~stronger, ~weaker,
  "7 - 6", "positive", "t7",      "t6",
  "8 - 7", "positive", "t8",      "t7",
  "3 - 4", "negative", "t3",      "t4",
  "2 - 3", "negative", "t2",      "t3"
)
hdi_width <- 0.90
rope      <- c(-0.1, 0.1)   # H2 (drift v): each step's 90% HDI lower bound > rope[2]
sv_bound  <- 0              # H3 (sv, natural scale): each step's 90% HDI lower bound > 0

# The two fits compared: full data (H2 folder) and this sensitivity fit.
fit_paths <- c(full        = file.path(project_root, "analyses", "h2_lba_drift", "artifacts", "02_emc_fit.RData"),
               sensitivity = file.path(artifacts_dir, "02_emc_fit.RData"))

# Okabe-Ito colours for the two fits.
fit_pal <- c(full = "#0072B2", sensitivity = "#E69F00")

#### EXECUTE PIPELINE ####

# 1. Drop the images below the cutoff; trials in EMC2 format -> artifacts/01_df.rds,
#    output/01_excluded_images.md.
source(file.path(code_dir, "01_prep_data.R"))

# 2. Fit the LBA (about 2-3 hours). Autosaves to artifacts/02_emc_fit.RData and
#    resumes from it if interrupted; a finished fit is not refitted.
source(file.path(code_dir, "02_fit_model.R"))

# 3. Convergence of the group-level parameters -> output/03_diagnostic.pdf.
source(file.path(code_dir, "03_diagnostics.R"))

# 4. Drift (H2) and sv (H3) steps, full vs sensitivity fit -> output/04_steps_comparison.{md,csv}.
source(file.path(code_dir, "04_steps_comparison.R"))

# 5. Figure: A drift steps with ROPE, B sv steps with zero line -> output/05_steps_comparison.{pdf,png}.
source(file.path(code_dir, "05_plot_comparison.R"))
