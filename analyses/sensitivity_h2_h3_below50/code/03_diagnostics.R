# reads: artifacts/02_emc_fit.RData, artifacts/02_fit_done.rds · writes: output/03_diagnostic.pdf

#### DIAGNOSTICS ####

fit_env <- new.env()
load(file.path(artifacts_dir, "02_emc_fit.RData"), envir = fit_env)
emc      <- Find(function(object) inherits(object, "emc"), mget(ls(fit_env), envir = fit_env))
fit_done <- readRDS(file.path(artifacts_dir, "02_fit_done.rds"))

# Group-level parameters only: population means (mu) and variances (sigma2), sample stage,
# one chain per list element so R-hat and ESS are computed across chains.
group_draws <- map(c("mu", "sigma2"), function(s) {
  # get_pars wraps the mcmc.list in a list named by the selection.
  as_draws_array(get_pars(emc, selection = s, merge_chains = FALSE, return_mcmc = TRUE)[[s]])
}) |>
  set_names(c("mu", "sigma2"))

summary_table <- imap(group_draws, function(d, s) {
  summarise_draws(d, ess_bulk, ess_tail, rhat) |> mutate(selection = s, .before = 1)
}) |>
  list_rbind() |>
  mutate(across(where(is.numeric), \(x) round(x, 2)))

trank_mu     <- mcmc_rank_overlay(group_draws$mu)
trank_sigma2 <- mcmc_rank_overlay(group_draws$sigma2)

# ASSUMED[pairs plot scope]: pairs plots of the six tracking drifts (H2) and the six
# tracking sv (H3, log scale as sampled); a 17 x 17 grid of every mu would be unreadable.
pairs_plot    <- mcmc_pairs(subset_draws(group_draws$mu, variable = paste0("v_cellvt", valence_levels)),
                            off_diag_args = list(size = 0.3, alpha = 0.2))
pairs_plot_sv <- mcmc_pairs(subset_draws(group_draws$mu, variable = paste0("sv_cellvt", valence_levels)),
                            off_diag_args = list(size = 0.3, alpha = 0.2))

pdf(file.path(output_dir, "03_diagnostic.pdf"), width = 10, height = 12)
grid.arrange(
  tableGrob(summary_table, rows = NULL, theme = ttheme_minimal(base_size = 8)),
  top = sprintf("Group-level parameters (sample stage). Fit: %.0f min; stop rule on mu and alpha: max R-hat %.3f, min ESS %.0f",
                fit_done$minutes, fit_done$rhat_max, fit_done$ess_min)
)
print(trank_mu)
print(trank_sigma2)
print(pairs_plot)
print(pairs_plot_sv)
dev.off()
