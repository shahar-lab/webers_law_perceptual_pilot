# reads: artifacts/collected.rds · writes: data/raw/task.csv, reports-raw/03_data-validation-task-raw.html

#### BUILD TASK (one row per main-task choice trial) ####

collected <- readRDS(file.path(artifacts_dir, "collected.rds"))

# Choice screens only: fixation and "too slow" screens, and attention-event audit rows
# (no trial_type), are not trials.
task_choice_rows <- collected |>
  filter(phase == "task", screen == "choice", !is.na(trial_type), is.na(event_type)) |>
  mutate(time_elapsed = as.numeric(time_elapsed), trial_num = as.integer(trial_num))

# ASSUMED[no time zero given]: time_elapsed is re-zeroed per participant to the end of
# trial 1 (jsPsych logs time_elapsed when a trial ends), stored as hms.
task_raw <- task_choice_rows |>
  group_by(prolific_id) |>
  mutate(time_elapsed = time_elapsed - time_elapsed[which.min(trial_num)]) |>
  ungroup() |>
  transmute(prolific_id, block, trial = trial_num, trial_in_block, category,
            valence_level, valence_direction, emotional_image, neutral_image,
            left_image, right_image, emotional_side, responded,
            choice = na_if(chosen_side, "none"), chosen_image, chose_emotional,
            norm_adherent, rt, window_status, window_left_ms, time_elapsed)

#### TYPE COERCION ####

# Every image column shares one level set (all image IDs shown in the task), so an image
# is the same level whether it was left, right, emotional, neutral or chosen.
image_levels <- sort(unique(c(task_raw$emotional_image, task_raw$neutral_image)))
image_cols   <- c("emotional_image", "neutral_image", "left_image", "right_image", "chosen_image")

task_raw <- task_raw |>
  mutate(
    prolific_id       = factor(prolific_id),
    across(all_of(image_cols), \(x) factor(x, levels = image_levels)),
    across(c(block, trial_in_block, valence_level), as.integer),
    category          = factor(category, levels = c("Animals", "Faces", "Landscapes", "Objects", "People")),
    valence_direction = factor(valence_direction, levels = c("negative", "positive")),
    emotional_side    = factor(emotional_side, levels = c("left", "right")),
    choice            = factor(choice, levels = c("left", "right")),
    across(c(responded, chose_emotional, norm_adherent), as.logical),
    rt                = as.numeric(rt),
    window_status     = factor(window_status, levels = c("ok", "left")),
    window_left_ms    = as.numeric(window_left_ms),
    time_elapsed      = hms(seconds = time_elapsed / 1000)
  ) |>
  arrange(prolific_id, trial)

cat("task raw:", nrow(task_raw), "trials,", n_distinct(task_raw$prolific_id), "participants;",
    "NA rt =", sum(is.na(task_raw$rt)), "; NA choice =", sum(is.na(task_raw$choice)), "\n")

write_csv(task_raw, file.path(raw_dir, "task.csv"), na = "NA")

#### DESCRIBE: DATA DICTIONARY ####

task_dictionary <- tribble(
  ~column,             ~class,      ~meaning,
  "prolific_id",       "factor",    "Prolific participant ID (the participant key in every raw table).",
  "block",             "integer",   "Block 1-5.",
  "trial",             "integer",   "Trial number within the task, 1-138.",
  "trial_in_block",    "integer",   "Trial number within the block.",
  "category",          "factor",    "Picture category. Levels: Animals (reference), Faces, Landscapes, Objects, People.",
  "valence_level",     "integer",   "Valence rating of the emotional picture: 2-4 negative, 6-8 positive.",
  "valence_direction", "factor",    "Levels: negative (reference), positive.",
  "emotional_image",   "factor",    "Image ID of the emotional picture. Levels: every image ID in the task (shared by all image columns).",
  "neutral_image",     "factor",    "Image ID of the neutral picture. Same levels.",
  "left_image",        "factor",    "Image ID shown on the left. Same levels.",
  "right_image",       "factor",    "Image ID shown on the right. Same levels.",
  "emotional_side",    "factor",    "Side of the emotional picture. Levels: left (reference), right.",
  "responded",         "logical",   "FALSE when the trial timed out with no key press.",
  "choice",            "factor",    "Side chosen. Levels: left (reference), right. NA when no response.",
  "chosen_image",      "factor",    "Image ID chosen. Same levels. NA when no response.",
  "chose_emotional",   "logical",   "Chose the emotional picture. NA when no response.",
  "norm_adherent",     "logical",   "Chose the more pleasant picture by its normative valence (positive emotional, or neutral over negative). NA when no response.",
  "rt",                "numeric",   "Response time from pair onset, ms. NA when no response.",
  "window_status",     "factor",    "Levels: ok (reference), left. left = participant left the window during this trial.",
  "window_left_ms",    "numeric",   "Time away from the window during this trial, ms.",
  "time_elapsed",      "hms",       "Time since the end of trial 1 for this participant."
)

write_data_validation_report(task_raw, task_dictionary, "task", prefix = "03_")
