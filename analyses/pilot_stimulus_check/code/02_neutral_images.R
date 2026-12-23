# reads: data/processed/task.csv
# writes: artifacts/02_neutral_images.rds, output/02_neutral_images.csv, output/02_neutral_images.md

#### NEUTRAL IMAGES: HOW OFTEN EACH IS CHOSEN, RELATIVE TO ITS TRIALS' LEVELS ####

task <- read_csv(file.path(data_path, "task.csv"), show_col_types = FALSE) |>
  mutate(valence_level = factor(valence_level, levels = valence_levels),
         chose_neutral = as.numeric(!chose_emotional))

# Each neutral image meets about 24 emotional images from both sides. Its residual on a
# trial is chose_neutral minus the mean of chose_neutral at that trial's valence level, so
# a positive mean residual = chosen more often than an average neutral image would be.
tail_z <- qnorm(1 - (1 - interval_width) / 2)
neutral_images <- task |>
  group_by(valence_level) |>
  mutate(residual = chose_neutral - mean(chose_neutral)) |>
  group_by(category, neutral_image) |>
  summarise(n = n(), p_chosen = mean(chose_neutral), resid_mean = mean(residual),
            se = sd(residual) / sqrt(n()), rt_median = median(rt), .groups = "drop") |>
  mutate(lower   = resid_mean - tail_z * se,
         upper   = resid_mean + tail_z * se,
         flagged = lower > 0 | upper < 0,
         flag    = case_when(lower > 0 ~ "chosen more than expected",
                             upper < 0 ~ "chosen less than expected",
                             .default  = "")) |>
  arrange(resid_mean)

saveRDS(neutral_images, file.path(artifacts_dir, "02_neutral_images.rds"))
write_csv(neutral_images, file.path(output_dir, "02_neutral_images.csv"))

by_category <- neutral_images |>
  group_by(category) |>
  summarise(images = n(), flagged = sum(flagged),
            expected_by_chance = round(images * (1 - interval_width), 1))

flagged_table <- neutral_images |>
  filter(flagged) |>
  transmute(neutral_image, n, p_chosen = round(p_chosen, 3), resid_mean = round(resid_mean, 3),
            lower = round(lower, 3), upper = round(upper, 3), flag)

writeLines(c(
  "# Neutral images: how often each is chosen, relative to expectation", "",
  "resid_mean = P(chose this neutral image) minus the mean P(chose neutral) at the valence levels of its trials.",
  paste0("Positive: more attractive than an average neutral image; negative: less. ",
         interval_width * 100, "% normal-approximation interval. Descriptive only: no image is excluded."), "",
  paste0("**Flag:** the interval excludes 0. About ", (1 - interval_width) * 100,
         "% of images are flagged by chance alone."), "",
  "## By category", "", kable(by_category, format = "pipe"), "",
  "## Flagged images", "", kable(flagged_table, format = "pipe")
), file.path(output_dir, "02_neutral_images.md"))

print(by_category)
print(flagged_table, n = 50)
