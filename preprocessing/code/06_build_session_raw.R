# reads: artifacts/collected.rds · writes: data/raw/session.csv, reports-raw/06_data-validation-session-raw.html

#### BUILD SESSION (one row per participant) ####

collected <- readRDS(file.path(artifacts_dir, "collected.rds"))

session_rows <- collected |>
  filter(!is.na(trial_type), is.na(event_type)) |>
  mutate(time_elapsed = as.numeric(time_elapsed),
         timestamp    = ymd_hms(timestamp))

session_raw <- session_rows |>
  group_by(prolific_id, participant_id, session, session_id, condition, screen_w, screen_h) |>
  summarise(
    started_at       = min(timestamp),
    session_duration = (max(time_elapsed) - min(time_elapsed)) / 1000,
    consent_given    = any(consent_given == "true", na.rm = TRUE),
    .groups = "drop"
  ) |>
  rename(pavlovia_id = participant_id, pavlovia_session = session, prolific_session_id = session_id)

#### TYPE COERCION ####

session_raw <- session_raw |>
  mutate(
    prolific_id      = factor(prolific_id),
    condition        = factor(condition, levels = c("perception")),
    across(c(screen_w, screen_h), as.integer),
    session_duration = hms(seconds = round(session_duration))
  ) |>
  arrange(prolific_id)

cat("session raw:", nrow(session_raw), "participants\n")

write_csv(session_raw, file.path(raw_dir, "session.csv"), na = "NA")

#### DESCRIBE: DATA DICTIONARY ####

session_dictionary <- tribble(
  ~column,               ~class,      ~meaning,
  "prolific_id",         "factor",    "Prolific participant ID.",
  "pavlovia_id",         "character", "Participant ID assigned by the experiment (in the file name).",
  "pavlovia_session",    "character", "Session code assigned by the experiment.",
  "prolific_session_id", "character", "Prolific session ID.",
  "condition",           "factor",    "Study condition. Levels: perception.",
  "screen_w",            "integer",   "Screen width, px.",
  "screen_h",            "integer",   "Screen height, px.",
  "started_at",          "POSIXct",   "UTC time of the first logged row.",
  "session_duration",    "hms",       "First to last logged row.",
  "consent_given",       "logical",   "Ticked the consent checkbox."
)

write_data_validation_report(session_raw, session_dictionary, "session", prefix = "06_")
