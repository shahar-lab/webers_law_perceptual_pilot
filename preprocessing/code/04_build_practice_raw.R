# reads: artifacts/collected.rds · writes: data/raw/practice.csv, reports-raw/04_data-validation-practice-raw.html

#### BUILD PRACTICE (one row per practice choice trial) ####

collected <- readRDS(file.path(artifacts_dir, "collected.rds"))

practice_raw <- collected |>
  filter(phase == "practice", screen == "choice", !is.na(trial_type), is.na(event_type)) |>
  transmute(prolific_id, trial = trial_num, practice_pair, category, positive_side,
            left_image, right_image, responded, choice = na_if(chosen_side, "none"),
            chosen_image, rt, window_status, window_left_ms)

#### TYPE COERCION ####

# Every image column shares one level set (all practice image IDs).
image_levels <- sort(unique(c(practice_raw$left_image, practice_raw$right_image)))

practice_raw <- practice_raw |>
  mutate(
    prolific_id    = factor(prolific_id),
    across(c(left_image, right_image, chosen_image), \(x) factor(x, levels = image_levels)),
    across(c(trial, practice_pair), as.integer),
    category       = factor(category, levels = c("Animals", "Faces", "Landscapes", "Objects", "People")),
    positive_side  = factor(positive_side, levels = c("left", "right")),
    responded      = as.logical(responded),
    choice         = factor(choice, levels = c("left", "right")),
    rt             = as.numeric(rt),
    window_status  = factor(window_status, levels = c("ok", "left")),
    window_left_ms = as.numeric(window_left_ms)
  ) |>
  arrange(prolific_id, trial)

cat("practice raw:", nrow(practice_raw), "trials,", n_distinct(practice_raw$prolific_id), "participants\n")

write_csv(practice_raw, file.path(raw_dir, "practice.csv"), na = "NA")

#### DESCRIBE: DATA DICTIONARY ####

practice_dictionary <- tribble(
  ~column,          ~class,      ~meaning,
  "prolific_id",    "factor",    "Prolific participant ID.",
  "trial",          "integer",   "Practice trial number, 1-6.",
  "practice_pair",  "integer",   "ID of the fixed practice pair, 1-6.",
  "category",       "factor",    "Picture category. Levels: Animals (reference), Faces, Landscapes, Objects, People.",
  "positive_side",  "factor",    "Side of the more pleasant practice picture. Levels: left (reference), right.",
  "left_image",     "factor",    "Image ID shown on the left. Levels: every practice image ID (shared by all image columns).",
  "right_image",    "factor",    "Image ID shown on the right. Same levels.",
  "responded",      "logical",   "FALSE when the trial timed out with no key press.",
  "choice",         "factor",    "Side chosen. Levels: left (reference), right. NA when no response.",
  "chosen_image",   "factor",    "Image ID chosen. Same levels. NA when no response.",
  "rt",             "numeric",   "Response time from pair onset, ms. NA when no response.",
  "window_status",  "factor",    "Levels: ok (reference), left.",
  "window_left_ms", "numeric",   "Time away from the window during this trial, ms."
)

write_data_validation_report(practice_raw, practice_dictionary, "practice", prefix = "04_")
