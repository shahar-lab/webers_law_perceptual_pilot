# reads: artifacts/collected.rds · writes: data/raw/open_text.csv, reports-raw/05_data-validation-open-text-raw.html

#### BUILD OPEN TEXT (one row per participant) ####

collected <- readRDS(file.path(artifacts_dir, "collected.rds"))

# Two free-text screens: "explanation" (the task in the participant's own words, before
# the task) and "experience" (comments on the experience, after it).
open_text_raw <- collected |>
  filter(phase %in% c("explanation", "experience"), !is.na(trial_type), is.na(event_type)) |>
  select(prolific_id, phase, text_response, rt) |>
  pivot_wider(names_from = phase, values_from = c(text_response, rt),
              names_glue = "{phase}_{.value}") |>
  select(prolific_id,
         task_explanation = explanation_text_response, explanation_rt = explanation_rt,
         experience_feedback = experience_text_response, experience_rt = experience_rt)

#### TYPE COERCION ####

open_text_raw <- open_text_raw |>
  mutate(
    prolific_id    = factor(prolific_id),
    across(c(task_explanation, experience_feedback), str_squish),
    across(c(explanation_rt, experience_rt), as.numeric)
  ) |>
  arrange(prolific_id)

cat("open text raw:", nrow(open_text_raw), "participants\n")

write_csv(open_text_raw, file.path(raw_dir, "open_text.csv"), na = "NA")

#### DESCRIBE: DATA DICTIONARY ####

open_text_dictionary <- tribble(
  ~column,               ~class,      ~meaning,
  "prolific_id",         "factor",    "Prolific participant ID.",
  "task_explanation",    "character", "The task explained in the participant's own words (before the task).",
  "explanation_rt",      "numeric",   "Time to submit the explanation, ms.",
  "experience_feedback", "character", "Free comments on the experience (after the task).",
  "experience_rt",       "numeric",   "Time to submit the feedback, ms."
)

write_data_validation_report(open_text_raw, open_text_dictionary, "open-text",
                             freetext_cols = c("task_explanation", "experience_feedback"),
                             prefix = "05_")
