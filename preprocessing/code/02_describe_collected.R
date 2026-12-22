# reads: artifacts/collected.rds, artifacts/demographics_collected.rds
# writes: reports-collected/02_summary-collected-data.html

#### DESCRIBE: LOAD ####

collected              <- readRDS(file.path(artifacts_dir, "collected.rds"))
demographics_collected <- readRDS(file.path(artifacts_dir, "demographics_collected.rds"))

# Trial rows are everything jsPsych logged as a trial; attention-event audit rows are not.
collected_trials <- collected |>
  filter(!is.na(trial_type), is.na(event_type)) |>
  mutate(trial_index    = as.integer(trial_index),
         time_elapsed   = as.numeric(time_elapsed),
         window_left_ms = as.numeric(window_left_ms),
         window_status  = coalesce(window_status, "ok"))

format_min_sec <- function(seconds) {
  seconds <- round(seconds)
  ifelse(is.na(seconds), NA_character_, sprintf("%d:%02d", seconds %/% 60, seconds %% 60))
}

#### DESCRIBE: ROWS ####

prolific_ids_completed <- demographics_collected |>
  filter(Status != "RETURNED") |>
  pull(`Participant id`)

row_summary_collected <- tibble(
  metric = c("Session files", "Rows", "Participants (session files)",
             "Prolific export rows", "Prolific: returned",
             "Session files matched in the Prolific export",
             "Prolific (not returned) without a session file"),
  value  = c(n_distinct(collected$source_file), nrow(collected), n_distinct(collected$prolific_id),
             nrow(demographics_collected), sum(demographics_collected$Status == "RETURNED"),
             sum(unique(collected$prolific_id) %in% demographics_collected$`Participant id`),
             sum(!prolific_ids_completed %in% collected$prolific_id))
)

#### DESCRIBE: PER PARTICIPANT ####

# One exit is one run of consecutive "left" trial rows, in trial order. NA window_status
# means no leave was logged (ok). Whole session and the main task (phase "task") apart.
count_window_exits <- function(df) {
  df |>
    arrange(prolific_id, trial_index) |>
    group_by(prolific_id) |>
    mutate(left_window = window_status == "left",
           exit_starts = left_window & !lag(left_window, default = FALSE)) |>
    summarise(exits = sum(exit_starts),
              away_s = round(sum(window_left_ms[left_window], na.rm = TRUE) / 1000, 1),
              .groups = "drop")
}

window_session <- count_window_exits(collected_trials) |>
  rename(session_exits = exits, session_away_s = away_s)
window_task    <- count_window_exits(filter(collected_trials, phase == "task")) |>
  rename(task_exits = exits, task_away_s = away_s)

choice_rows <- filter(collected_trials, screen == "choice")

per_participant <- collected_trials |>
  group_by(prolific_id) |>
  summarise(session_time = format_min_sec((max(time_elapsed) - min(time_elapsed)) / 1000)) |>
  left_join(window_session, by = "prolific_id") |>
  left_join(window_task, by = "prolific_id") |>
  left_join(count(filter(collected, !is.na(event_type)), prolific_id, name = "attention_events"),
            by = "prolific_id") |>
  left_join(choice_rows |>
              group_by(prolific_id) |>
              summarise(practice_trials = sum(phase == "practice"),
                        task_trials     = sum(phase == "task"),
                        missed_trials   = sum(phase == "task" & responded == "false"),
                        median_rt_ms    = median(as.numeric(rt[phase == "task"]), na.rm = TRUE)),
            by = "prolific_id") |>
  mutate(attention_events = coalesce(attention_events, 0L)) |>
  arrange(desc(task_exits), desc(missed_trials))

#### DESCRIBE: PROLIFIC EXPORT ####

prolific_status <- count(demographics_collected, Status, name = "rows")

prolific_without_session <- demographics_collected |>
  filter(Status != "RETURNED", !`Participant id` %in% collected$prolific_id) |>
  select(prolific_id = `Participant id`, status = Status, started_at = `Started at`,
         time_taken_s = `Time taken`)

#### WRITE COLLECTED-DATA REPORT (html) ####

summary_report_css <- "
body { font-family: -apple-system, Segoe UI, Helvetica, Arial, sans-serif;
       max-width: 1100px; margin: 2rem auto; padding: 0 1rem; color: #222; }
h1 { border-bottom: 2px solid #333; padding-bottom: 0.3rem; }
h2 { margin-top: 2rem; color: #333; }
table { border-collapse: collapse; margin: 0.5rem 0 1.5rem; font-size: 0.9rem; }
th, td { border: 1px solid #ddd; padding: 4px 10px; text-align: left; white-space: nowrap; }
th { background: #333; color: #fff; }
tbody tr:nth-child(even) { background: #f6f6f6; }
tbody tr:hover { background: #eef4fb; }
p.note { color: #555; font-size: 0.9rem; max-width: 60rem; }
"

collected_report_html <- c(
  "<html><head><meta charset=\"UTF-8\"><title>Summary of collected data</title>",
  paste0("<style>", summary_report_css, "</style></head><body>"),
  "<h1>Summary of collected data</h1>",
  "<h2>Rows</h2>", kable(row_summary_collected, format = "html"),
  "<h2>Per participant</h2>",
  paste("<p class=\"note\">session_time is the first-to-last logged row (m:ss).",
        "One exit is one run of consecutive trials marked <i>left</i>;",
        "session_* counts the whole session, task_* the main task only.",
        "attention_events counts the audit rows (blur, tab hidden, fullscreen exit).",
        "missed_trials and median_rt_ms are over the main-task choice trials.</p>"),
  kable(per_participant, format = "html"),
  "<h2>Prolific export: status</h2>", kable(prolific_status, format = "html"),
  "<h2>Prolific submissions (not returned) without a session file</h2>",
  kable(prolific_without_session, format = "html"),
  "</body></html>"
)
writeLines(collected_report_html, file.path(reports_collected_dir, "02_summary-collected-data.html"))
