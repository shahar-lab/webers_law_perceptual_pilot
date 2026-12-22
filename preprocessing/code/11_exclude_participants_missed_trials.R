# reads: artifacts/10_after_window_exits.rds, data/raw/task.csv
# writes: artifacts/11_after_missed_trials.rds, reports-processed/exclusion.md

#### EXCLUDE PARTICIPANTS: TOO MANY MISSED TRIALS ####

step10   <- readRDS(file.path(artifacts_dir, "10_after_window_exits.rds"))
task_raw <- read_csv(file.path(raw_dir, "task.csv"), show_col_types = FALSE)

after_window_pids      <- step10$after_window_pids
exclusion_report_lines <- step10$exclusion_report_lines

missed_by_participant <- task_raw |>
  mutate(prolific_id = as.character(prolific_id)) |>
  filter(prolific_id %in% after_window_pids) |>
  group_by(prolific_id) |>
  summarise(n_trials   = n(),
            n_missed   = sum(!responded),
            pct_missed = 100 * n_missed / n_trials)

pids_excluded <- missed_by_participant |>
  filter(pct_missed > max_missed_pct) |>
  pull(prolific_id)

after_missed_pids <- setdiff(after_window_pids, pids_excluded)

missed_criterion_text <- paste0(
  "Missed (no response) more than ", max_missed_pct, "% of the choice trials"
)

exclusion_report_lines <- c(
  exclusion_report_lines,
  paste0("2. ", missed_criterion_text, ". Started with ", length(after_window_pids),
         " participants, excluded ", length(pids_excluded), ", ",
         length(after_missed_pids), " left.")
)
writeLines(exclusion_report_lines, file.path(reports_processed_dir, "exclusion.md"))

saveRDS(
  list(after_window_pids      = after_window_pids,
       after_missed_pids      = after_missed_pids,
       missed_by_participant  = missed_by_participant,
       missed_criterion_text  = missed_criterion_text,
       exclusion_report_lines = exclusion_report_lines),
  file.path(artifacts_dir, "11_after_missed_trials.rds")
)
