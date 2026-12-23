# reads: data/processed/task.csv
# writes: artifacts/01_emotional_images.rds, output/01_emotional_images.csv, output/01_emotional_images.md

#### EMOTIONAL IMAGES: ADHERENCE AND RT PER IMAGE ####

task <- read_csv(file.path(data_path, "task.csv"), show_col_types = FALSE) |>
  mutate(valence_level = factor(valence_level, levels = valence_levels),
         side          = if_else(as.numeric(as.character(valence_level)) < 5, "negative", "positive"))

level_means <- task |>
  group_by(side, valence_level) |>
  summarise(level_p = mean(norm_adherent), .groups = "drop")

# Jeffreys interval: Beta(k + 0.5, n - k + 0.5) quantiles.
tail_p <- (1 - interval_width) / 2
emotional_images <- task |>
  group_by(side, valence_level, category, emotional_image) |>
  summarise(n = n(), k = sum(norm_adherent), rt_median = median(rt), .groups = "drop") |>
  mutate(p     = k / n,
         lower = qbeta(tail_p,     k + 0.5, n - k + 0.5),
         upper = qbeta(1 - tail_p, k + 0.5, n - k + 0.5)) |>
  left_join(level_means, by = c("side", "valence_level"))

# Nearest level mean on the same side only: adherence is not comparable across sides,
# because the question ("which is more pleasant?") frames the two sides differently.
# Adherence 0.5 ("neutral") is also a candidate: an emotional image chosen at chance
# behaves like a second neutral image. Without it, images weaker than the weakest level
# (4 or 6) could never be flagged.
nearest_level <- function(p, s) {
  candidates <- filter(level_means, side == s) |>
    transmute(label = as.character(valence_level), level_p) |>
    add_row(label = "neutral (0.5)", level_p = 0.5)
  candidates$label[which.min(abs(candidates$level_p - p))]
}

emotional_images <- emotional_images |>
  mutate(nearest_level       = map2_chr(p, side, nearest_level),
         differs_from_level  = level_p < lower | level_p > upper,
         flagged             = differs_from_level & nearest_level != valence_level,
         reversed            = upper < 0.5) |>
  arrange(valence_level, p)

saveRDS(emotional_images, file.path(artifacts_dir, "01_emotional_images.rds"))
write_csv(emotional_images, file.path(output_dir, "01_emotional_images.csv"))

by_level <- emotional_images |>
  group_by(valence_level) |>
  summarise(images = n(), level_p = round(first(level_p), 3),
            differs_from_level = sum(differs_from_level), flagged = sum(flagged),
            reversed = sum(reversed),
            expected_by_chance = round(images * (1 - interval_width), 1))

flagged_table <- emotional_images |>
  filter(flagged) |>
  transmute(valence_level, emotional_image, n, p = round(p, 3), lower = round(lower, 3),
            upper = round(upper, 3), level_p = round(level_p, 3), behaves_like = nearest_level,
            rt_median = round(rt_median))

writeLines(c(
  "# Emotional images: norm adherence per image", "",
  paste0("Adherence = P(norm-adherent choice) on the image's trials; ", interval_width * 100,
         "% Jeffreys interval. Descriptive only: no image is excluded."), "",
  "**Flag:** the interval excludes the image's own level mean, *and* the image's adherence is closer",
  "to another level's mean on the same side, or to 0.5 (it behaves like that level, or like a neutral image).",
  "**Reversed:** the whole interval is below 0.5: most participants chose against the norm for this image.", "",
  paste0("With ", interval_width * 100, "% intervals, about ", (1 - interval_width) * 100,
         "% of images per level differ from their level mean by chance alone."), "",
  "## By level", "", kable(by_level, format = "pipe"), "",
  "## Flagged images", "", kable(flagged_table, format = "pipe")
), file.path(output_dir, "01_emotional_images.md"))

print(by_level)
print(flagged_table, n = 50)
