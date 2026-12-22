# reads: artifacts/02_emc_fit.RData
# writes: artifacts/05_level_draws.rds, artifacts/05_step_draws.rds,
#         output/05_step_differences.md, output/05_step_differences.csv

#### DRIFT STEPS ####

fit_env <- new.env()
load(file.path(artifacts_dir, "02_emc_fit.RData"), envir = fit_env)
emc <- Find(function(object) inherits(object, "emc"), mget(ls(fit_env), envir = fit_env))

# Group-level means, parameters x draws (sample stage, chains merged).
mu <- get_pars(emc, selection = "mu", merge_chains = TRUE, return_mcmc = FALSE)

tracking_pars <- paste0("v_cellvt", valence_levels)
level_draws <- as_tibble(t(mu[tracking_pars, ])) |>
  mutate(.draw = row_number()) |>
  pivot_longer(-.draw, names_to = "parameter", values_to = "v") |>
  mutate(valence_level = factor(str_remove(parameter, "v_cellvt"), levels = valence_levels))

# Each step is stronger minus weaker, within each draw.
step_draws <- intensity_steps |>
  mutate(draws = map2(stronger, weaker, \(s, w) tibble(.draw = seq_len(ncol(mu)),
                                                      difference = mu[s, ] - mu[w, ]))) |>
  select(step, direction, draws) |>
  unnest(draws) |>
  mutate(step = factor(step, levels = intensity_steps$step))

step_summary <- step_draws |>
  group_by(step, direction) |>
  median_hdi(difference, .width = hdi_width) |>
  left_join(step_draws |> group_by(step) |>
              summarise(pd = 100 * max(mean(difference > 0), mean(difference < 0)),
                        pct_above_rope = 100 * mean(difference > rope[2])),
            by = "step") |>
  transmute(step, direction, median = round(difference, 3),
            hdi_lower = round(.lower, 3), hdi_upper = round(.upper, 3),
            pd = round(pd, 2), pct_above_rope = round(pct_above_rope, 2),
            hdi_above_rope = .lower > rope[2])

h2_supported <- all(step_summary$hdi_above_rope)

writeLines(c(
  "# Drift-rate steps of the tracking accumulator (stronger - weaker intensity)", "",
  paste0("Group-level v (population mean). Positive steps: emotional accumulator; negative steps: neutral accumulator. ",
         hdi_width * 100, "% HDI; ROPE [", rope[1], ", ", rope[2], "]; pd = probability of direction."), "",
  knitr::kable(step_summary, format = "pipe"), "",
  paste0("H2 criterion (perception): every 90% HDI entirely above the ROPE (lower bound > ", rope[2], "). ",
         "Met: ", h2_supported, ".")
), file.path(output_dir, "05_step_differences.md"))

write_csv(step_summary, file.path(output_dir, "05_step_differences.csv"))
saveRDS(level_draws, file.path(artifacts_dir, "05_level_draws.rds"))
saveRDS(step_draws,  file.path(artifacts_dir, "05_step_draws.rds"))
print(step_summary)
