# reads: artifacts/04_step_draws.rds
# writes: output/05_steps_comparison.pdf, output/05_steps_comparison.png

#### FIGURE: STEPS OF BOTH FITS, SIDE BY SIDE ####

step_draws <- readRDS(file.path(artifacts_dir, "04_step_draws.rds")) |>
  mutate(step = fct_rev(step))   # first step on top

plot_steps <- function(par, bound_band, x_label) {
  draws <- filter(step_draws, parameter == par)
  max_abs <- max(abs(c(range(draws$difference), bound_band)))

  ggplot(draws, aes(x = difference, y = step, fill = fit, colour = fit)) +
    { if (length(bound_band) == 2)
        annotate("rect", xmin = bound_band[1], xmax = bound_band[2], ymin = -Inf, ymax = Inf,
                 fill = "grey85", alpha = 0.6) } +
    geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.6) +
    stat_halfeye(point_interval = "median_hdi", .width = hdi_width, slab_alpha = 0.45,
                 position = position_dodge(width = 0.6), height = 0.55, point_size = 1.8) +
    scale_fill_manual(values = fit_pal, name = "Fit") +
    scale_colour_manual(values = fit_pal, name = "Fit") +
    coord_cartesian(xlim = c(-max_abs, max_abs)) +
    theme_minimal(base_size = 13) +
    theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
          legend.position = "top", legend.justification = "right") +
    labs(x = x_label, y = "Step (stronger - weaker)")
}

panel_a <- plot_steps("v", rope,
                      paste0("H2: drift step (grey band = ROPE [", rope[1], ", ", rope[2], "])"))
panel_b <- plot_steps("sv", sv_bound,
                      "H3: sv step, natural scale (criterion: HDI above 0)")

p_final <- (panel_a / panel_b) +
  plot_layout(guides = "collect") +
  plot_annotation(tag_levels = "A",
                  caption = paste0("Points and bars: median and ", hdi_width * 100,
                                   "% HDI. full = all images; sensitivity = images with adherence < ",
                                   adherence_cutoff, " removed.")) &
  theme(plot.tag = element_text(face = "bold", size = 14), legend.position = "top")

ggsave(file.path(output_dir, "05_steps_comparison.pdf"), plot = p_final, width = 10, height = 10, bg = "white")
ggsave(file.path(output_dir, "05_steps_comparison.png"), plot = p_final, width = 10, height = 10, dpi = 300, bg = "white")
