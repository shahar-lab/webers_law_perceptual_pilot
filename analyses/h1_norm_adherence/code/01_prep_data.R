# reads: data/processed/task.csv · writes: artifacts/01_df.rds

#### PREPARE TRIALS ####

df <- read_csv(file.path(data_path, "task.csv"), show_col_types = FALSE) |>
  transmute(
    prolific_id   = factor(prolific_id),
    valence_level = factor(valence_level, levels = valence_levels),
    norm_adherent = as.integer(norm_adherent)
  )

cat("Trials:", nrow(df), " participants:", n_distinct(df$prolific_id),
    " NA norm_adherent:", sum(is.na(df$norm_adherent)), "\n")
print(count(df, valence_level))

saveRDS(df, file.path(artifacts_dir, "01_df.rds"))
