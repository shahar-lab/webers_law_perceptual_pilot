# reads: data/processed/task.csv · writes: artifacts/01_df.rds, artifacts/01_subject_key.rds

#### PREPARE TRIALS FOR EMC2 ####

task <- read_csv(file.path(data_path, "task.csv"), show_col_types = FALSE)

# EMC2 subjects are numbered 1..N; the key maps them back to Prolific IDs.
subject_key <- tibble(prolific_id = sort(unique(task$prolific_id))) |>
  mutate(subjects = factor(seq_along(prolific_id)))

df <- task |>
  left_join(subject_key, by = "prolific_id") |>
  transmute(
    subjects = subjects,
    vg       = factor(valence_level, levels = valence_levels),
    R        = factor(if_else(chose_emotional, "emotional", "neutral"),
                      levels = c("emotional", "neutral")),
    rt       = rt / 1000
  ) |>
  as.data.frame()

cat("Trials:", nrow(df), " subjects:", nlevels(df$subjects),
    " NA:", sum(!complete.cases(df)), " rt range (s):", round(range(df$rt), 3), "\n")
print(table(df$vg, df$R))

saveRDS(df,          file.path(artifacts_dir, "01_df.rds"))
saveRDS(subject_key, file.path(artifacts_dir, "01_subject_key.rds"))
