# reads: artifacts/04_step_draws.rds, artifacts/04_level_draws.rds
# writes: output/06_posterior_steps.pdf, output/06_posterior_steps.png

#### PLOT POSTERIORS: STEP DIFFERENCES ON TWO SCALES ####

step_draws  <- readRDS(file.path(artifacts_dir, "04_step_draws.rds"))
level_draws <- readRDS(file.path(artifacts_dir, "04_level_draws.rds"))

# Panel B: each draw's level means become ms, then stronger - weaker.
# exp() keeps the sign, so pd matches panel A; the size is in ms.
ms_wide <- level_draws |>
  mutate(ms = exp(level_mean)) |>
  select(.draw, valence_level, ms) |>
  pivot_wider(names_from = valence_level, values_from = ms)

ms_step_draws <- intensity_steps |>
  mutate(draws = map2(stronger, weaker, \(s, w) tibble(.draw      = ms_wide$.draw,
                                                      difference = ms_wide[[s]] - ms_wide[[w]]))) |>
  select(step, draws) |>
  unnest(draws) |>
  mutate(step = factor(step, levels = intensity_steps$step))

# Step differences are effects, so a symmetric axis, a zero line, and pd.
plot_steps <- function(draws, x_label, label_format) {
  stats <- draws |>
    group_by(step) |>
    summarise(med = median(difference),
              pd  = 100 * max(mean(difference > 0), mean(difference < 0))) |>
    mutate(label = sprintf(label_format, step, med, pd))

  max_abs <- max(abs(range(draws$difference)))

  ggplot(draws, aes(x = difference, y = 0, fill = step, colour = step)) +
    stat_slab(alpha = 0.50) +
    stat_pointinterval(point_interval = "median_hdi", .width = hdi_width, point_size = 2) +
    geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.7) +
    # Median lines stop at the slab tops (y = 1) so they do not cross the labels above.
    geom_segment(data = stats, aes(x = med, xend = med, y = 0, yend = 1, colour = step),
                 linetype = "dashed", linewidth = 0.4, show.legend = FALSE) +
    geom_text(data = stats, aes(x = -max_abs, y = Inf, label = label, colour = step),
              hjust = 0, vjust = seq(1.4, by = 1.3, length.out = nrow(stats)),
              size = 3, show.legend = FALSE) +
    scale_fill_manual(values = step_pal, guide = guide_legend(override.aes = list(alpha = 0.7))) +
    scale_colour_manual(values = step_pal, guide = "none") +
    posterior_theme +
    labs(x = x_label, fill = "Step") +
    coord_cartesian(xlim = c(-max_abs, max_abs), ylim = c(0, 1.3), clip = "off")
}

panel_a <- plot_steps(step_draws,
                      x_label      = paste0("Step difference, stronger - weaker (", scale_label, ")"),
                      label_format = "%s: [median = %.2f, pd = %.2f%%]")
panel_b <- plot_steps(ms_step_draws,
                      x_label      = "Step difference, stronger - weaker (geometric-mean RT, ms)",
                      label_format = "%s: [median = %.0f ms, pd = %.2f%%]") +
  scale_x_continuous(breaks = scales::breaks_width(200))

p_final <- (panel_a / panel_b) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

plot_name <- "06_posterior_steps"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = 10, height = 8, dpi = 300, bg = "white")
print(ms_step_draws |> group_by(step) |> median_hdi(difference, .width = hdi_width))
