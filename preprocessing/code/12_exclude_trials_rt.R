# reads: artifacts/11_after_missed_trials.rds, data/raw/task.csv
# writes: artifacts/12_after_rt.rds, reports-processed/exclusion.md

#### EXCLUDE TRIALS: NO RESPONSE OR RT UNDER rt_min_ms ####

step11   <- readRDS(file.path(artifacts_dir, "11_after_missed_trials.rds"))
task_raw <- read_csv(file.path(raw_dir, "task.csv"), show_col_types = FALSE)

after_missed_pids      <- step11$after_missed_pids
exclusion_report_lines <- step11$exclusion_report_lines

task_after_missed <- task_raw |>
  mutate(prolific_id = as.character(prolific_id)) |>
  filter(prolific_id %in% after_missed_pids)

task_after_rt <- task_after_missed |>
  filter(responded, !is.na(rt), !is.na(choice), rt >= rt_min_ms)

n_started   <- nrow(task_after_missed)
n_no_resp   <- sum(!task_after_missed$responded)
n_fast      <- sum(task_after_missed$rt < rt_min_ms, na.rm = TRUE)
n_excluded  <- n_started - nrow(task_after_rt)
n_left      <- nrow(task_after_rt)

rt_criterion_text <- paste0("Trials with no response or with RT under ", rt_min_ms, " ms")

exclusion_report_lines <- c(
  exclusion_report_lines,
  paste0("3. ", rt_criterion_text, ". Started with ", n_started, " trials, excluded ",
         n_excluded, " (", n_no_resp, " no response, ", n_fast, " RT under ", rt_min_ms,
         " ms), ", n_left, " left."),
  "",
  paste0("Final: ", length(after_missed_pids), " participants, ", n_left, " task trials.")
)
writeLines(exclusion_report_lines, file.path(reports_processed_dir, "exclusion.md"))

saveRDS(
  list(after_missed_pids      = after_missed_pids,
       task_after_missed      = task_after_missed,
       task_after_rt          = task_after_rt,
       n_no_resp              = n_no_resp,
       n_fast                 = n_fast,
       rt_criterion_text      = rt_criterion_text,
       exclusion_report_lines = exclusion_report_lines),
  file.path(artifacts_dir, "12_after_rt.rds")
)
