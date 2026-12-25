# reads: artifacts/02_emc_fit.RData
# writes: output/08_sv_by_valence.pdf, output/08_sv_by_valence.png

#### SIMPLE VIEW: TRACKING-ACCUMULATOR sv AS A FUNCTION OF VALENCE ####

# One point per valence level: the posterior median of the group-level sv on the
# natural scale (exp() of each draw). Point estimates only, no intervals, one colour.
fit_env <- new.env()
load(file.path(artifacts_dir, "02_emc_fit.RData"), envir = fit_env)
emc <- Find(function(object) inherits(object, "emc"), mget(ls(fit_env), envir = fit_env))

mu <- get_pars(emc, selection = "mu", merge_chains = TRUE, return_mcmc = FALSE)
sv <- exp(mu[paste0("sv_cellvt", valence_levels), ])

sv_medians <- tibble(valence = as.numeric(valence_levels),
                     sv      = apply(sv, 1, median))

p_sv <- ggplot(sv_medians, aes(x = valence, y = sv)) +
  geom_line(colour = "black", linewidth = 0.6) +
  geom_point(colour = "black", size = 3) +
  scale_x_continuous(breaks = as.numeric(valence_levels)) +
  labs(x = "Valence level", y = "sv (posterior median)") +
  theme_classic(base_size = 13)

ggsave(file.path(output_dir, "08_sv_by_valence.pdf"), plot = p_sv, width = 6, height = 4.5, bg = "white")
ggsave(file.path(output_dir, "08_sv_by_valence.png"), plot = p_sv, width = 6, height = 4.5, dpi = 300, bg = "white")
print(sv_medians)
