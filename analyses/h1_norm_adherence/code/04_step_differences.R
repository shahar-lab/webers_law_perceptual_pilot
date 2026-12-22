# reads: artifacts/02_fit.rds
# writes: artifacts/04_level_draws.rds, artifacts/04_step_draws.rds,
#         output/04_step_differences.md, output/04_step_differences.csv

#### STEP DIFFERENCES ####

fit <- readRDS(file.path(artifacts_dir, "02_fit.rds"))

# One row per draw and valence level, on the model scale.
level_draws <- as_draws_df(fit) |>
  as_tibble() |>
  select(.draw, starts_with("b_valence_level")) |>
  pivot_longer(-.draw, names_to = "valence_level", names_prefix = "b_valence_level",
               values_to = "level_mean") |>
  mutate(valence_level = factor(valence_level, levels = valence_levels))

# Each step is stronger minus weaker, computed within each draw.
step_draws <- intensity_steps |>
  left_join(rename(level_draws, stronger = valence_level, stronger_mean = level_mean),
            by = "stronger", relationship = "one-to-many") |>
  left_join(rename(level_draws, weaker = valence_level, weaker_mean = level_mean),
            by = c("weaker", ".draw")) |>
  mutate(difference = stronger_mean - weaker_mean,
         step       = factor(step, levels = intensity_steps$step)) |>
  select(.draw, step, direction, difference)

step_summary <- step_draws |>
  group_by(step, direction) |>
  median_hdi(difference, .width = hdi_width) |>
  left_join(step_draws |>
              group_by(step) |>
              summarise(pd = 100 * max(mean(difference > 0), mean(difference < 0))),
            by = "step") |>
  mutate(hdi_in_predicted_direction = if (predicted_direction == "above") .lower > 0 else .upper < 0) |>
  transmute(step, direction, median = round(difference, 3),
            hdi_lower = round(.lower, 3), hdi_upper = round(.upper, 3),
            pd = round(pd, 2), hdi_in_predicted_direction)

h1_supported <- all(step_summary$hdi_in_predicted_direction)

writeLines(c(
  "# Step differences (stronger - weaker intensity)", "",
  paste0("Scale: ", scale_label, ". Interval: ", hdi_width * 100, "% HDI. pd = probability of direction."), "",
  knitr::kable(step_summary, format = "pipe"), "",
  paste0("H1 criterion in this model: every 90% HDI entirely ", predicted_direction, " 0. ",
         "Met: ", h1_supported, ".")
), file.path(output_dir, "04_step_differences.md"))

write_csv(step_summary, file.path(output_dir, "04_step_differences.csv"))
saveRDS(level_draws, file.path(artifacts_dir, "04_level_draws.rds"))
saveRDS(step_draws,  file.path(artifacts_dir, "04_step_draws.rds"))
print(step_summary)
