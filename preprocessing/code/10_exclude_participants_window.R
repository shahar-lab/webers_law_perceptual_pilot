# reads: data/raw/task.csv, artifacts/collected.rds
# writes: artifacts/10_after_window_exits.rds, reports-processed/exclusion.md,
#         reports-processed/10_window_exits.md

#### EXCLUDE PARTICIPANTS: LEAVING THE WINDOW DURING THE TASK ####

task_raw  <- read_csv(file.path(raw_dir, "task.csv"), show_col_types = FALSE)
collected <- readRDS(file.path(artifacts_dir, "collected.rds"))

all_pids <- sort(unique(as.character(task_raw$prolific_id)))

# ASSUMED[task = main-task rows]: every main-task row (choice, fixation, too-slow) in
# trial order; practice and instruction screens are outside this criterion.
# One exit is one run of consecutive "left" rows; NA window_status counts as ok.
window_by_participant <- collected |>
  filter(phase == "task", !is.na(trial_type), is.na(event_type), prolific_id %in% all_pids) |>
  mutate(trial_index    = as.integer(trial_index),
         window_status  = coalesce(window_status, "ok"),
         window_left_ms = as.numeric(window_left_ms)) |>
  arrange(prolific_id, trial_index) |>
  group_by(prolific_id) |>
  mutate(left_window = window_status == "left",
         exit_starts = left_window & !lag(left_window, default = FALSE)) |>
  summarise(n_window_exits = sum(exit_starts),
            trials_left    = sum(left_window),
            time_away_s    = round(sum(window_left_ms[left_window], na.rm = TRUE) / 1000, 1)) |>
  mutate(fails_criterion = n_window_exits > window_exit_max) |>
  arrange(desc(n_window_exits), desc(time_away_s))

pids_failing     <- window_by_participant$prolific_id[window_by_participant$fails_criterion]
pids_excluded    <- if (apply_window_exclusion) pids_failing else character()
after_window_pids <- setdiff(all_pids, pids_excluded)

window_criterion_text <- paste0(
  "Left the window more than ", window_exit_max, " times during the task"
)
applied_text <- if (apply_window_exclusion) "" else
  paste0(" Reported only: ", length(pids_failing), " participants meet the criterion and were kept.")

exclusion_report_lines <- c(
  "# Exclusion summary", "",
  paste0("1. ", window_criterion_text, ". Started with ", length(all_pids),
         " participants, excluded ", length(pids_excluded), ", ",
         length(after_window_pids), " left.", applied_text)
)
writeLines(exclusion_report_lines, file.path(reports_processed_dir, "exclusion.md"))

writeLines(c(
  "# Window exits during the task", "",
  paste0("Criterion: ", window_criterion_text, ". Applied: ", apply_window_exclusion, "."), "",
  "Participants with at least one exit:", "",
  kable(filter(window_by_participant, n_window_exits > 0), format = "pipe")
), file.path(reports_processed_dir, "10_window_exits.md"))

saveRDS(
  list(all_pids              = all_pids,
       after_window_pids     = after_window_pids,
       pids_failing          = pids_failing,
       window_by_participant = window_by_participant,
       window_criterion_text = window_criterion_text,
       exclusion_report_lines = exclusion_report_lines),
  file.path(artifacts_dir, "10_after_window_exits.rds")
)
