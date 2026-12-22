# reads: artifacts/02_fit.rds · writes: output/03_diagnostic.pdf

#### DIAGNOSTICS ####

fit        <- readRDS(file.path(artifacts_dir, "02_fit.rds"))
draws_full <- as_draws_array(fit)

# Population-level parameters only: drop the per-participant r_ draws and Stan internals.
population_vars <- variables(draws_full)[grepl("^(b_|sd_|cor_|sigma$)", variables(draws_full))]
draws           <- subset_draws(draws_full, variable = population_vars)

summary_table <- summarise_draws(draws, ess_bulk, ess_tail, rhat)
summary_table[-1] <- round(summary_table[-1], 2)

n_divergent <- sum(nuts_params(fit) |> filter(Parameter == "divergent__") |> pull(Value))

trank_plot <- mcmc_rank_overlay(draws)

# ASSUMED[pairs plot scope]: the pairs plot shows the level means (b_) and sigma only;
# all 21 sd/cor parameters would make an unreadable 27 x 27 grid. They are in the table
# and the rank plots.
pairs_vars <- population_vars[grepl("^(b_|sigma$)", population_vars)]
pairs_plot <- mcmc_pairs(subset_draws(draws, variable = pairs_vars),
                         off_diag_args = list(size = 0.3, alpha = 0.2))

pdf(file.path(output_dir, "03_diagnostic.pdf"), width = 10, height = 12)
grid.arrange(
  tableGrob(summary_table, rows = NULL, theme = ttheme_minimal(base_size = 9)),
  top = paste0("ESS and R-hat, population-level parameters. Divergent transitions: ", n_divergent)
)
print(trank_plot)
print(pairs_plot)
dev.off()
