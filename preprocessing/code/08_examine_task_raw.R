# reads: data/raw/task.csv · writes: reports-raw/08_examining_task_raw.md

#### EXAMINE RAW TASK DATA ####

df <- read_csv(file.path(raw_dir, "task.csv"), show_col_types = FALSE)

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
  summarise(n_trials        = n(),
            n_missed        = sum(!responded),
            pct_missed      = round(100 * mean(!responded), 1),
            n_fast_rt       = sum(rt < rt_min_ms, na.rm = TRUE),
            rt_median       = median(rt, na.rm = TRUE),
            pct_emotional   = round(100 * mean(chose_emotional, na.rm = TRUE), 1),
            pct_norm        = round(100 * mean(norm_adherent, na.rm = TRUE), 1),
            pct_left        = round(100 * mean(choice == "left", na.rm = TRUE), 1)) |>
  arrange(desc(pct_missed), desc(n_fast_rt))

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
  "# Examining the raw task data", "",
  "Built by `preprocessing/code/08_examine_task_raw.R` on `data/raw/task.csv`.",
  "Every main-task choice trial is kept at this stage.", "",
  "## Sample overview", "",    kable(sample_overview, format = "pipe"), "",
  "## Numeric columns", "",    kable(numeric_columns, format = "pipe"), "",
  "## Per valence level", "",  kable(per_valence, format = "pipe"), "",
  "## Per category", "",       kable(per_category, format = "pipe"), "",
  "## Per participant", "",
  "pct_emotional = chose the emotional picture; pct_norm = chose the more pleasant picture by its normative valence.", "",
  kable(per_participant, format = "pipe")
)
writeLines(report_lines, file.path(reports_raw_dir, "08_examining_task_raw.md"))
