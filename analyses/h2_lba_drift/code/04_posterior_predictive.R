# reads: artifacts/02_emc_fit.RData, artifacts/01_df.rds
# writes: artifacts/04_predicted.rds, output/04_ppc.pdf, output/04_ppc.png

#### POSTERIOR PREDICTIVE CHECK ####

fit_env <- new.env()
load(file.path(artifacts_dir, "02_emc_fit.RData"), envir = fit_env)
emc <- Find(function(object) inherits(object, "emc"), mget(ls(fit_env), envir = fit_env))
df  <- readRDS(file.path(artifacts_dir, "01_df.rds"))

# Simulates every participant's trials from n_post_predict posterior draws.
# predict() uses mclapply, which allows only one core on Windows.
predicted <- predict(emc, n_post = n_post_predict, n_cores = 1)
saveRDS(predicted, file.path(artifacts_dir, "04_predicted.rds"))

# The tracking (norm-adherent) response: emotional for valence 6-8, neutral for 2-4.
add_tracking <- function(d) {
  d |> mutate(tracking = if_else(vg %in% c("6", "7", "8"), R == "emotional", R == "neutral"))
}
rt_probs <- c(0.1, 0.5, 0.9)

summarise_trials <- function(d) {
  choice <- d |> group_by(vg) |> summarise(p_tracking = mean(tracking), .groups = "drop")
  rt_q   <- d |> filter(tracking) |> group_by(vg) |>
    reframe(quantile = paste0("q", rt_probs * 100), rt = quantile(rt, rt_probs))
  list(choice = choice, rt_q = rt_q)
}

observed  <- summarise_trials(add_tracking(df))
predicted <- add_tracking(as_tibble(predicted)) |>
  group_by(postn) |>
  group_modify(\(d, key) {
    s <- summarise_trials(d)
    left_join(s$choice, s$rt_q, by = "vg", relationship = "one-to-many")
  }) |>
  ungroup()

pred_choice <- predicted |> distinct(postn, vg, p_tracking) |> group_by(vg) |>
  median_qi(p_tracking, .width = 0.90)
pred_rt     <- predicted |> group_by(vg, quantile) |> median_qi(rt, .width = 0.90)

panel_a <- ggplot(pred_choice, aes(vg, p_tracking)) +
  geom_pointrange(aes(ymin = .lower, ymax = .upper), colour = "#0072B2", size = 0.4) +
  geom_point(data = observed$choice, colour = "#D55E00", size = 2.5, shape = 4, stroke = 1.2) +
  coord_cartesian(ylim = c(0, 1)) +
  labs(x = "Valence group", y = "P(norm-adherent choice)") +
  theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank())

panel_b <- ggplot(pred_rt, aes(vg, rt, group = quantile)) +
  geom_pointrange(aes(ymin = .lower, ymax = .upper), colour = "#0072B2", size = 0.4) +
  geom_point(data = observed$rt_q, colour = "#D55E00", size = 2.5, shape = 4, stroke = 1.2) +
  labs(x = "Valence group", y = "RT quantile (s), norm-adherent choices",
       caption = "Cross = observed; point and bar = predicted median and 90% interval over posterior draws. Quantiles 10%, 50%, 90%.") +
  theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank())

p_final <- (panel_a | panel_b) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

ggsave(file.path(output_dir, "04_ppc.pdf"), plot = p_final, width = 10, height = 5, bg = "white")
ggsave(file.path(output_dir, "04_ppc.png"), plot = p_final, width = 10, height = 5, dpi = 300, bg = "white")
