rm(list = ls())

#### SETUP ####

library(EMC2)
library(here)
library(tidyverse)
library(posterior)
library(bayesplot)
library(ggdist)
library(patchwork)
library(gridExtra)

project_root  <- here::here()
code_dir      <- file.path(project_root, "analyses", "h2_lba_drift", "code")
artifacts_dir <- file.path(project_root, "analyses", "h2_lba_drift", "artifacts")
output_dir    <- file.path(project_root, "analyses", "h2_lba_drift", "output")
data_path     <- file.path(project_root, "data", "processed")
models_dir    <- file.path(project_root, "models")

dir.create(artifacts_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(output_dir,    recursive = TRUE, showWarnings = FALSE)

# Model: lba_constrained_fixA (validated in the simulation repo's sample-size and
# recovery studies). Tracking accumulator = emotional for valence 6-8, neutral for 2-4.
model_name <- "lba_constrained_fixA"
source(file.path(models_dir, model_name, paste0(model_name, "_emc2.R")))
design_fitted     <- get(paste0("design_", model_name))
prior_fitted      <- get(paste0("prior_", model_name))
par_groups_fitted <- get(paste0("par_groups_", model_name))

valence_levels <- c("2", "3", "4", "6", "7", "8")

# Sampler settings as in the simulation. All counts are per chain.
n_chains      <- 4
step_size     <- 100
max_tries     <- 18       # at most 1800 iterations per stage
stop_criteria <- list(
  preburn = list(iter = 150),
  burn    = list(iter = 1500, max_gd = 1.1, selection = c("mu", "alpha"), omit_mpsrf = TRUE),
  adapt   = list(min_unique = 600),
  sample  = list(iter = 1500, max_gd = 1.1, min_es = 150, selection = c("mu", "alpha"), omit_mpsrf = TRUE))

# H2 test: steps of the group-level tracking drift v, stronger minus weaker intensity.
intensity_steps <- tribble(
  ~step,   ~direction, ~stronger,   ~weaker,
  "7 - 6", "positive", "v_cellvt7", "v_cellvt6",
  "8 - 7", "positive", "v_cellvt8", "v_cellvt7",
  "3 - 4", "negative", "v_cellvt3", "v_cellvt4",
  "2 - 3", "negative", "v_cellvt2", "v_cellvt3"
)
hdi_width <- 0.90
rope      <- c(-0.1, 0.1)   # H2: each step's 90% HDI lies entirely above rope[2]

n_post_predict <- 100       # posterior draws simulated for the predictive check

# Figure style shared by 06 and 07. Okabe-Ito: warm for negative valence, cool for positive.
level_pal <- c("2" = "#D55E00", "3" = "#E69F00", "4" = "#CC79A7",
               "6" = "#56B4E9", "7" = "#009E73", "8" = "#0072B2")
step_pal  <- c("7 - 6" = "#56B4E9", "8 - 7" = "#0072B2",
               "3 - 4" = "#E69F00", "2 - 3" = "#D55E00")

posterior_theme <- theme_minimal(base_size = 13) +
  theme(panel.grid             = element_blank(),
        axis.title.y           = element_blank(),
        axis.text.y            = element_blank(),
        axis.ticks.y           = element_blank(),
        axis.line.y            = element_blank(),
        axis.line.x            = element_line(colour = "grey30"),
        legend.position        = "inside",
        legend.position.inside = c(1, 0.95),
        legend.justification   = c("right", "top"),
        legend.background      = element_blank(),
        legend.key             = element_blank())

#### EXECUTE PIPELINE ####

# 1. Trials in EMC2 format: subjects, vg, R (emotional / neutral), rt in seconds.
source(file.path(code_dir, "01_prep_data.R"))

# 2. Fit the LBA (about 2-3 hours). Autosaves to artifacts/02_emc_fit.RData and
#    resumes from it if interrupted; a finished fit is not refitted.
source(file.path(code_dir, "02_fit_model.R"))

# 3. Convergence of the group-level parameters -> output/03_diagnostic.pdf.
source(file.path(code_dir, "03_diagnostics.R"))

# 4. Posterior predictive check per valence group -> output/04_ppc.{pdf,png}.
source(file.path(code_dir, "04_posterior_predictive.R"))

# 5. Drift steps draw by draw, 90% HDI vs ROPE -> output/05_step_differences.md.
source(file.path(code_dir, "05_step_differences.R"))

# 6. Posterior figure: A tracking drifts, B steps with ROPE -> output/06_posterior_h2.{pdf,png}.
source(file.path(code_dir, "06_plot_posteriors.R"))

# 7. Exploratory: tracking sv levels and steps (no ROPE) -> output/07_posterior_sv.{pdf,png},
#    output/07_sv_steps.{md,csv}.
source(file.path(code_dir, "07_plot_sv.R"))

# 8. Simple view: sv posterior median per valence level, no intervals -> output/08_sv_by_valence.{pdf,png}.
source(file.path(code_dir, "08_plot_sv_simple.R"))
