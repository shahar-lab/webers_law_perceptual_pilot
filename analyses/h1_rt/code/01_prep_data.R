# reads: data/processed/task.csv · writes: artifacts/01_df.rds

#### PREPARE TRIALS ####

df <- read_csv(file.path(data_path, "task.csv"), show_col_types = FALSE) |>
  transmute(
    prolific_id   = factor(prolific_id),
    valence_level = factor(valence_level, levels = valence_levels),
    log_rt        = log(rt)
  )

cat("Trials:", nrow(df), " participants:", n_distinct(df$prolific_id),
    " NA log_rt:", sum(is.na(df$log_rt)), " log_rt range:", round(range(df$log_rt), 2), "\n")
print(count(df, valence_level))

saveRDS(df, file.path(artifacts_dir, "01_df.rds"))
