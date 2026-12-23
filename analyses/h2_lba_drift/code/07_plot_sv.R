# reads: artifacts/02_emc_fit.RData
# writes: output/07_posterior_sv.pdf, output/07_posterior_sv.png, output/07_sv_steps.md, output/07_sv_steps.csv

#### EXPLORATORY: DRIFT VARIABILITY (sv) OF THE TRACKING ACCUMULATOR ####

fit_env <- new.env()
load(file.path(artifacts_dir, "02_emc_fit.RData"), envir = fit_env)
emc <- Find(function(object) inherits(object, "emc"), mget(ls(fit_env), envir = fit_env))

# sv is sampled on the log scale; exp() of each draw gives the natural scale. The other
# accumulator's sv is fixed at 1 (log sv = 0), so each tracking sv is relative to 1.
mu <- get_pars(emc, selection = "mu", merge_chains = TRUE, return_mcmc = FALSE)
sv <- exp(mu[paste0("sv_cellvt", valence_levels), ])

sv_level_draws <- as_tibble(t(sv)) |>
  mutate(.draw = row_number()) |>
  pivot_longer(-.draw, names_to = "parameter", values_to = "sv") |>
  mutate(valence_level = factor(str_remove(parameter, "sv_cellvt"), levels = valence_levels))

sv_step_draws <- intensity_steps |>
  mutate(draws = map2(str_replace(stronger, "^v_", "sv_"), str_replace(weaker, "^v_", "sv_"),
                      \(s, w) tibble(.draw = seq_len(ncol(sv)), difference = sv[s, ] - sv[w, ]))) |>
  select(step, draws) |>
  unnest(draws) |>
  mutate(step = factor(step, levels = intensity_steps$step))

# Steps are descriptive: no ROPE was set for sv, so HDI and pd only.
sv_step_stats <- sv_step_draws |>
  group_by(step) |>
  median_hdi(difference, .width = hdi_width) |>
  left_join(sv_step_draws |> group_by(step) |>
              summarise(pd = 100 * max(mean(difference > 0), mean(difference < 0))), by = "step") |>
  transmute(step, median = round(difference, 3), hdi_lower = round(.lower, 3),
            hdi_upper = round(.upper, 3), pd = round(pd, 2),
            label = sprintf("%s: [median = %.2f, pd = %.2f%%]", step, difference, pd))

writeLines(c("# Exploratory: tracking-accumulator sv steps (stronger - weaker intensity)", "",
             "Group-level sv on the natural scale (other accumulator fixed at 1). 90% HDI; pd = probability of direction. No ROPE.", "",
             knitr::kable(select(sv_step_stats, -label), format = "pipe")),
           file.path(output_dir, "07_sv_steps.md"))
write_csv(select(sv_step_stats, -label), file.path(output_dir, "07_sv_steps.csv"))

level_stats <- sv_level_draws |>
  group_by(valence_level) |>
  summarise(med = median(sv)) |>
  mutate(label = sprintf("%s: [median = %.2f]", valence_level, med))
r         <- range(c(sv_level_draws$sv, 1))
level_lim <- c(r[1] - 0.20 * diff(r), r[2] + 0.20 * diff(r))
max_abs   <- max(abs(range(sv_step_draws$difference)))

draw_panel <- function(draws, x, fill, stats, lim, ref, pal, x_label, fill_label, medians) {
  ggplot(draws, aes(x = {{ x }}, y = 0, fill = {{ fill }}, colour = {{ fill }})) +
    stat_slab(alpha = 0.50) +
    stat_pointinterval(point_interval = "median_hdi", .width = hdi_width, point_size = 2) +
    geom_vline(xintercept = ref, linetype = "dashed", colour = "grey40", linewidth = 0.7) +
    { if (medians) geom_segment(data = stats, aes(x = med, xend = med, y = 0, yend = 1),
                                linetype = "dashed", linewidth = 0.4, show.legend = FALSE) } +
    geom_text(data = stats, aes(x = lim[1], y = Inf, label = label),
              hjust = 0, vjust = seq(1.4, by = 1.3, length.out = nrow(stats)), size = 3, show.legend = FALSE) +
    scale_fill_manual(values = pal, guide = guide_legend(override.aes = list(alpha = 0.7))) +
    scale_colour_manual(values = pal, guide = "none") +
    posterior_theme +
    labs(x = x_label, fill = fill_label) +
    coord_cartesian(xlim = lim, ylim = c(0, 1.3), clip = "off")
}

panel_a <- draw_panel(sv_level_draws, sv, valence_level, level_stats, level_lim, 1, level_pal,
                      "Group-level sv of the tracking accumulator (dashed line = fixed sv of the other accumulator, 1)",
                      "Valence level", medians = FALSE)
panel_b <- draw_panel(sv_step_draws, difference, step, rename(sv_step_stats, med = median),
                      c(-max_abs, max_abs), 0, step_pal,
                      "sv step, stronger - weaker (exploratory, no ROPE)", "Step", medians = TRUE)

p_final <- (panel_a / panel_b) + plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

ggsave(file.path(output_dir, "07_posterior_sv.pdf"), plot = p_final, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, "07_posterior_sv.png"), plot = p_final, width = 10, height = 8, dpi = 300, bg = "white")
print(select(sv_step_stats, -label))
