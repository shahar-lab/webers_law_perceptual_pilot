# reads: fit_paths (full fit from analyses/h2_lba_drift/, sensitivity fit from artifacts/)
# writes: artifacts/04_step_draws.rds, output/04_steps_comparison.md, output/04_steps_comparison.csv

#### DRIFT (H2) AND sv (H3) STEPS, FULL VS SENSITIVITY FIT ####

# Group-level means as a parameters x draws matrix (sample stage, chains merged).
load_mu <- function(path) {
  fit_env <- new.env()
  load(path, envir = fit_env)
  emc <- Find(function(object) inherits(object, "emc"), mget(ls(fit_env), envir = fit_env))
  get_pars(emc, selection = "mu", merge_chains = TRUE, return_mcmc = FALSE)
}

# Steps draw by draw. v is used as sampled; sv is sampled on the log scale, so each
# draw is exp()-transformed first (natural scale; the other accumulator's sv is 1).
step_draws_for <- function(mu, fit_name) {
  scales <- list(v = identity, sv = exp)
  imap(scales, function(transform, par) {
    intensity_steps |>
      mutate(draws = map2(stronger, weaker, \(s, w) tibble(
        .draw      = seq_len(ncol(mu)),
        difference = transform(mu[paste0(par, "_cellv", s), ]) - transform(mu[paste0(par, "_cellv", w), ])))) |>
      select(step, draws) |>
      unnest(draws) |>
      mutate(parameter = par)
  }) |>
    list_rbind() |>
    mutate(fit = fit_name)
}

step_draws <- imap(fit_paths, \(path, fit_name) step_draws_for(load_mu(path), fit_name)) |>
  list_rbind() |>
  mutate(step      = factor(step, levels = intensity_steps$step),
         fit       = factor(fit, levels = names(fit_paths)),
         parameter = factor(parameter, levels = c("v", "sv")))

# Criteria: H2 (v) lower bound > rope[2]; H3 (sv, natural scale) lower bound > sv_bound.
step_summary <- step_draws |>
  group_by(parameter, step, fit) |>
  median_hdi(difference, .width = hdi_width) |>
  left_join(step_draws |> group_by(parameter, step, fit) |>
              summarise(pd = 100 * max(mean(difference > 0), mean(difference < 0)), .groups = "drop"),
            by = c("parameter", "step", "fit")) |>
  mutate(bound    = if_else(parameter == "v", rope[2], sv_bound),
         criterion_met = .lower > bound) |>
  transmute(parameter, step, fit, median = round(difference, 3), hdi_lower = round(.lower, 3),
            hdi_upper = round(.upper, 3), pd = round(pd, 2), criterion_met) |>
  arrange(parameter, step, fit)

verdicts <- step_summary |>
  group_by(parameter, fit) |>
  summarise(steps_met = sum(criterion_met), all_met = all(criterion_met), .groups = "drop") |>
  mutate(hypothesis = if_else(parameter == "v", "H2 (drift)", "H3 (sv)"), .before = 1)

writeLines(c(
  "# Sensitivity: drift (H2) and sv (H3) steps with and without the low-adherence images", "",
  paste0("full = all images (analyses/h2_lba_drift/); sensitivity = images with observed adherence < ",
         adherence_cutoff, " removed. Group-level means; steps = stronger - weaker; ",
         hdi_width * 100, "% HDI; pd = probability of direction."), "",
  paste0("**H2 (v):** met if every step's HDI lower bound > ", rope[2], " (ROPE [", rope[1], ", ", rope[2], "]). ",
         "**H3 (sv, natural scale):** met if every step's HDI lower bound > ", sv_bound, "."), "",
  "## Verdicts", "", kable(verdicts, format = "pipe"), "",
  "## Steps", "", kable(step_summary, format = "pipe")
), file.path(output_dir, "04_steps_comparison.md"))

write_csv(step_summary, file.path(output_dir, "04_steps_comparison.csv"))
saveRDS(step_draws, file.path(artifacts_dir, "04_step_draws.rds"))
print(verdicts)
print(step_summary, n = Inf)
