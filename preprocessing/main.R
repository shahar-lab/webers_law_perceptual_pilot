rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(hms)
library(knitr)
library(scales)

project_root            <- here::here()
preprocessing_dir       <- file.path(project_root, "preprocessing")
code_dir                <- file.path(preprocessing_dir, "code")
artifacts_dir           <- file.path(preprocessing_dir, "artifacts")
output_dir              <- file.path(preprocessing_dir, "output")
reports_collected_dir   <- file.path(output_dir, "reports-collected")
reports_raw_dir         <- file.path(output_dir, "reports-raw")
reports_processed_dir   <- file.path(output_dir, "reports-processed")
collected_dir           <- file.path(project_root, "data", "collected")   # data as it arrived — READ-ONLY
raw_dir                 <- file.path(project_root, "data", "raw")
processed_dir           <- file.path(project_root, "data", "processed")

# Cutoffs the Job Card approved. Use these variables in the filters and in exclusion.md.
window_exit_max         <- 3        # most window exits allowed (more than 3 is excluded)
apply_window_exclusion  <- TRUE     # FALSE = report window exits only, exclude nobody
max_missed_pct          <- 20       # most % of choice trials with no response allowed
rt_min_ms               <- 150      # trials with a faster RT are dropped

dir.create(artifacts_dir,         recursive = TRUE, showWarnings = FALSE)
dir.create(reports_collected_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(reports_raw_dir,       recursive = TRUE, showWarnings = FALSE)
dir.create(reports_processed_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(raw_dir,               recursive = TRUE, showWarnings = FALSE)
dir.create(processed_dir,         recursive = TRUE, showWarnings = FALSE)

# Renders empty report cells as blanks rather than "NA".
options(knitr.kable.NA = "")

# Shared helper that writes one data-validation HTML per tidy table.
source(file.path(code_dir, "converting_data_validation.R"))

#### COLLECTED DATA ####

# 1. Read and row-bind the Pavlovia session CSVs and the Prolific demographics export.
source(file.path(code_dir, "01_read_collected.R"))

# 2. Describe collected data as it arrived -> reports-collected/02_summary-collected-data.html.
source(file.path(code_dir, "02_describe_collected.R"))

#### RAW DATA ####

# 3-7. Split the collected log into tidy tables, type every column, write each to
# data/raw/, and write each a NN_data-validation-<name>-raw.html under reports-raw/.
source(file.path(code_dir, "03_build_task_raw.R"))
source(file.path(code_dir, "04_build_practice_raw.R"))
source(file.path(code_dir, "05_build_open_text_raw.R"))
source(file.path(code_dir, "06_build_session_raw.R"))
source(file.path(code_dir, "07_build_demographics_raw.R"))

# 8. Examine the raw task data -> reports-raw/08_examining_task_raw.md.
source(file.path(code_dir, "08_examine_task_raw.R"))

#### PROCESSED DATA ####

# Exclude participants who left the window more than 3 times during the task.
source(file.path(code_dir, "10_exclude_participants_window.R"))

# Exclude participants with more than 20% of choice trials missed (no response).
source(file.path(code_dir, "11_exclude_participants_missed_trials.R"))

# Exclude trials with no response or with RT under 150 ms.
source(file.path(code_dir, "12_exclude_trials_rt.R"))

# Write surviving task, practice, open-text, session and demographics rows to data/processed/.
source(file.path(code_dir, "13_write_processed_data.R"))

# Examine the processed task data -> reports-processed/14_examining_task_processed.md.
source(file.path(code_dir, "14_examine_task_processed.R"))

# Plot the RT distribution and RT by trial of the surviving trials (descriptive only).
source(file.path(code_dir, "15_plot_rt.R"))

# Write manuscript Participants and Data treatment excerpts from the exclusion cascade.
source(file.path(code_dir, "16_write_manuscript_excerpts.R"))
