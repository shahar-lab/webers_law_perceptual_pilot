rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(knitr)
library(ggrepel)
library(patchwork)

project_root  <- here::here()
code_dir      <- file.path(project_root, "analyses", "pilot_stimulus_check", "code")
artifacts_dir <- file.path(project_root, "analyses", "pilot_stimulus_check", "artifacts")
output_dir    <- file.path(project_root, "analyses", "pilot_stimulus_check", "output")
data_path     <- file.path(project_root, "data", "processed")

dir.create(artifacts_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(output_dir,    recursive = TRUE, showWarnings = FALSE)

# Valence group of the emotional picture: 2-4 negative, 6-8 positive.
valence_levels <- c("2", "3", "4", "6", "7", "8")

# Width of every per-image interval (as the 90% HDIs elsewhere in the project).
interval_width <- 0.90

# Okabe-Ito: warm colours for negative valence, cool for positive (as in H1 and H2).
level_pal    <- c("2" = "#D55E00", "3" = "#E69F00", "4" = "#CC79A7",
                  "6" = "#56B4E9", "7" = "#009E73", "8" = "#0072B2")
category_pal <- c(Animals = "#E69F00", Faces = "#56B4E9", Landscapes = "#009E73",
                  Objects = "#0072B2", People = "#CC79A7")

#### EXECUTE PIPELINE ####

# 1. Emotional images: adherence (Jeffreys interval), median RT, flags
#    -> output/01_emotional_images.{csv,md}.
source(file.path(code_dir, "01_emotional_images.R"))

# 2. Neutral images: P(chose neutral) relative to the trial's level, flags
#    -> output/02_neutral_images.{csv,md}.
source(file.path(code_dir, "02_neutral_images.R"))

# 3. Figure: A emotional images by level, B neutral images -> output/03_image_check.{pdf,png}.
source(file.path(code_dir, "03_plot_images.R"))
