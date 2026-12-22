# reads: data/processed/task.csv · writes: reports-processed/14_examining_task_processed.md

#### EXAMINE PROCESSED TASK DATA ####

df <- read_csv(file.path(processed_dir, "task.csv"), show_col_types = FALSE)

numeric_columns <- df |>
  select(where(is.numeric)) |>
  pivot_longer(everything(), names_to = "column", values_to = "value") |>
  group_by(column) |>
  summarise(n_missing = sum(is.na(value)),
            min  = round(min(value, na.rm = TRUE), 2),
            mean = round(mean(value, na.rm = TRUE), 2),
            max  = round(max(value, na.rm = TRUE), 2))

trials_per_participant <- count(df, prolific_id, name = "n_trials")

sample_overview <- tibble(
  metric = c("Trials", "Participants", "Trials per participant (min / median / max)",
             "Trials with no response", "RT mean (SD), ms", "RT range, ms",
             paste0("Trials with RT < ", rt_min_ms, " ms")),
  value  = c(format(nrow(df), big.mark = ","), n_distinct(df$prolific_id),
             paste(min(trials_per_participant$n_trials), median(trials_per_participant$n_trials),
                   max(trials_per_participant$n_trials), sep = " / "),
             sum(!df$responded),
             paste0(round(mean(df$rt, na.rm = TRUE)), " (", round(sd(df$rt, na.rm = TRUE)), ")"),
             paste(range(df$rt, na.rm = TRUE), collapse = " to "),
             sum(df$rt < rt_min_ms, na.rm = TRUE))
)

per_participant <- df |>
  group_by(prolific_id) |>
  summarise(n_trials      = n(),
            rt_median     = median(rt, na.rm = TRUE),
            pct_emotional = round(100 * mean(chose_emotional, na.rm = TRUE), 1),
            pct_norm      = round(100 * mean(norm_adherent, na.rm = TRUE), 1),
            pct_left      = round(100 * mean(choice == "left", na.rm = TRUE), 1)) |>
  arrange(n_trials, pct_norm)

per_valence <- df |>
  group_by(valence_direction, valence_level) |>
  summarise(n_trials      = n(),
            rt_median     = median(rt, na.rm = TRUE),
            pct_emotional = round(100 * mean(chose_emotional, na.rm = TRUE), 1),
            pct_norm      = round(100 * mean(norm_adherent, na.rm = TRUE), 1),
            .groups = "drop")

per_category <- df |>
  group_by(category) |>
  summarise(n_trials  = n(),
            rt_median = median(rt, na.rm = TRUE),
            pct_norm  = round(100 * mean(norm_adherent, na.rm = TRUE), 1))

report_lines <- c(
  "# Examining the processed task data", "",
  "Built by `preprocessing/code/14_examine_task_processed.R` on `data/processed/task.csv`,",
  "after every exclusion step in `exclusion.md`.", "",
  "## Sample overview", "",    kable(sample_overview, format = "pipe"), "",
  "## Numeric columns", "",    kable(numeric_columns, format = "pipe"), "",
  "## Per valence level", "",  kable(per_valence, format = "pipe"), "",
  "## Per category", "",       kable(per_category, format = "pipe"), "",
  "## Per participant", "",
  "pct_emotional = chose the emotional picture; pct_norm = chose the more pleasant picture by its normative valence.", "",
  kable(per_participant, format = "pipe")
)
writeLines(report_lines, file.path(reports_processed_dir, "14_examining_task_processed.md"))
