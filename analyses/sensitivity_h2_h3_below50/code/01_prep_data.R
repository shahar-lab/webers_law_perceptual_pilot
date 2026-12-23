# reads: data/processed/task.csv
# writes: artifacts/01_df.rds, artifacts/01_subject_key.rds, artifacts/01_excluded_images.rds,
#         output/01_excluded_images.md

#### DROP LOW-ADHERENCE IMAGES; PREPARE TRIALS FOR EMC2 ####

task <- read_csv(file.path(data_path, "task.csv"), show_col_types = FALSE)

# Observed norm adherence of each emotional image, over all its trials.
excluded_images <- task |>
  group_by(valence_level, emotional_image) |>
  summarise(n = n(), adherence = mean(norm_adherent), .groups = "drop") |>
  filter(adherence < adherence_cutoff) |>
  arrange(valence_level, adherence)

task_kept <- filter(task, !emotional_image %in% excluded_images$emotional_image)

# EMC2 subjects are numbered 1..N; the key maps them back to Prolific IDs.
subject_key <- tibble(prolific_id = sort(unique(task_kept$prolific_id))) |>
  mutate(subjects = factor(seq_along(prolific_id)))

df <- task_kept |>
  left_join(subject_key, by = "prolific_id") |>
  transmute(
    subjects = subjects,
    vg       = factor(valence_level, levels = valence_levels),
    R        = factor(if_else(chose_emotional, "emotional", "neutral"),
                      levels = c("emotional", "neutral")),
    rt       = rt / 1000
  ) |>
  as.data.frame()

writeLines(c(
  paste0("# Images excluded: observed norm adherence < ", adherence_cutoff), "",
  kable(mutate(excluded_images, adherence = round(adherence, 3)), format = "pipe"), "",
  paste0("Trials: ", nrow(task), " -> ", nrow(df), " (", nrow(task) - nrow(df), " removed); ",
         "participants: ", nlevels(df$subjects), ".")
), file.path(output_dir, "01_excluded_images.md"))

cat("Excluded images:", nrow(excluded_images), " trials:", nrow(task), "->", nrow(df),
    " subjects:", nlevels(df$subjects), " NA:", sum(!complete.cases(df)), "\n")
print(table(df$vg, df$R))

saveRDS(df,              file.path(artifacts_dir, "01_df.rds"))
saveRDS(subject_key,     file.path(artifacts_dir, "01_subject_key.rds"))
saveRDS(excluded_images, file.path(artifacts_dir, "01_excluded_images.rds"))
