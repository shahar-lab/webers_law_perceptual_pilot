# reads: artifacts/10_after_window_exits.rds, artifacts/11_after_missed_trials.rds,
#        artifacts/12_after_rt.rds, data/processed/demographics.csv
# writes: reports-processed/16_participants_excerpt.md, reports-processed/16_data_treatment_excerpt.md

#### WRITE MANUSCRIPT EXCERPTS ####

step10       <- readRDS(file.path(artifacts_dir, "10_after_window_exits.rds"))
step11       <- readRDS(file.path(artifacts_dir, "11_after_missed_trials.rds"))
step12       <- readRDS(file.path(artifacts_dir, "12_after_rt.rds"))
demographics <- read_csv(file.path(processed_dir, "demographics.csv"), show_col_types = FALSE)

n_recruited    <- length(step10$all_pids)
n_window       <- n_recruited - length(step10$after_window_pids)
n_window_flag  <- length(step10$pids_failing)
n_missed       <- length(step11$after_window_pids) - length(step11$after_missed_pids)
n_final        <- length(step11$after_missed_pids)
n_trials_in    <- nrow(step12$task_after_missed)
n_final_trials <- nrow(step12$task_after_rt)
pct_no_resp    <- round(100 * step12$n_no_resp / n_trials_in, 2)
pct_fast       <- round(100 * step12$n_fast / n_trials_in, 2)
mean_trials    <- round(n_final_trials / n_final, 2)

n_female <- sum(demographics$sex == "Female", na.rm = TRUE)
n_male   <- sum(demographics$sex == "Male", na.rm = TRUE)
n_no_sex <- n_final - n_female - n_male
age_mean <- format(round(mean(demographics$age, na.rm = TRUE), 1), nsmall = 1)
age_sd   <- format(round(sd(demographics$age, na.rm = TRUE), 1), nsmall = 1)
age_min  <- min(demographics$age, na.rm = TRUE)
age_max  <- max(demographics$age, na.rm = TRUE)

no_sex_text  <- if (n_no_sex > 0) paste0(", ", n_no_sex, " not reported") else ""
participants <- function(n) if (n == 1) "1 participant" else paste0(n, " participants")

participants_excerpt <- paste0(
  "**Participants.** ", n_recruited, " adults recruited via Prolific completed the study. ",
  "After exclusions, the analysed sample comprised ", n_final, " participants (",
  n_female, " female, ", n_male, " male", no_sex_text, "; *M*<sub>age</sub> = ", age_mean,
  " years, *SD* = ", age_sd, ", range = ", age_min, "–", age_max, "); the exclusion ",
  "criteria are detailed in the Data Treatment section."
)

window_text <- if (n_window > 0) {
  paste0("Of the ", n_recruited, " participants who completed the study, we excluded ",
         participants(n_window), " who left the study window more than ", window_exit_max,
         " times during the task. ")
} else {
  paste0("We recorded how often each of the ", n_recruited, " participants who completed ",
         "the study left the study window during the task. ", participants(n_window_flag),
         " left it more than ", window_exit_max, " times; no participant was excluded ",
         "on this basis. ")
}

data_treatment_excerpt <- paste0(
  "**Data treatment.** ", window_text,
  "We excluded ", participants(n_missed), " who did not respond on more than ",
  max_missed_pct, "% of the choice trials. From the remaining participants we omitted ",
  "trials with no response (", step12$n_no_resp, " trials, ", pct_no_resp, "% of trials) ",
  "and trials with implausibly fast response times (< ", rt_min_ms, " ms; ", step12$n_fast,
  " trials, ", pct_fast, "% of trials). The final dataset comprised ",
  format(n_final_trials, big.mark = ","), " trials from ", n_final, " participants (",
  mean_trials, " trials per participant on average)."
)

writeLines(c("# Participants", "", participants_excerpt),
           file.path(reports_processed_dir, "16_participants_excerpt.md"))
writeLines(c("# Data treatment", "", data_treatment_excerpt),
           file.path(reports_processed_dir, "16_data_treatment_excerpt.md"))
