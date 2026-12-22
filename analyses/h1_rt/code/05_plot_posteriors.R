# reads: artifacts/04_level_draws.rds, artifacts/04_step_draws.rds
# writes: output/05_posterior_h1.pdf, output/05_posterior_h1.png

#### PLOT POSTERIORS: LEVEL MEANS AND STEP DIFFERENCES ####

level_draws <- readRDS(file.path(artifacts_dir, "04_level_draws.rds"))
step_draws  <- readRDS(file.path(artifacts_dir, "04_step_draws.rds"))

# Okabe-Ito: warm colours for negative valence, cool colours for positive.
level_pal <- c("2" = "#D55E00", "3" = "#E69F00", "4" = "#CC79A7",
               "6" = "#56B4E9", "7" = "#009E73", "8" = "#0072B2")
step_pal  <- c("7 - 6" = "#56B4E9", "8 - 7" = "#0072B2",
               "3 - 4" = "#E69F00", "2 - 3" = "#D55E00")

posterior_theme <- theme_minimal(base_size = 13) +
  theme(panel.grid             = element_blank(),
        axis.title.y           = element_blank(),
        axis.text.y            = element_blank(),
        axis.ticks.y           = element_blank(),
        axis.line.y            = element_blank(),
        axis.line.x            = element_line(colour = "grey30"),
        legend.position        = "inside",
        legend.position.inside = c(1, 0.95),
        legend.justification   = c("right", "top"),
        legend.background      = element_blank(),
        legend.key             = element_blank())

# Panel A: level means are not effects, so no zero line and no pd.
level_stats <- level_draws |>
  group_by(valence_level) |>
  summarise(med = median(level_mean)) |>
  mutate(label = sprintf("%s: [median = %.2f]", valence_level, med))

r         <- range(level_draws$level_mean)
level_lim <- c(r[1] - 0.20 * diff(r), r[2] + 0.20 * diff(r))

panel_a <- ggplot(level_draws, aes(x = level_mean, y = 0, fill = valence_level, colour = valence_level)) +
  stat_slab(alpha = 0.50) +
  stat_pointinterval(point_interval = "median_hdi", .width = hdi_width, point_size = 2) +
  geom_text(data = level_stats, aes(x = level_lim[1], y = Inf, label = label, colour = valence_level),
            hjust = 0, vjust = seq(1.4, by = 1.3, length.out = nrow(level_stats)),
            size = 3, show.legend = FALSE) +
  scale_fill_manual(values = level_pal, guide = guide_legend(override.aes = list(alpha = 0.7))) +
  scale_colour_manual(values = level_pal, guide = "none") +
  posterior_theme +
  labs(x = paste0("Valence-level mean (", scale_label, ")"), fill = "Valence level") +
  coord_cartesian(xlim = level_lim, ylim = c(0, 1.3), clip = "off")

# Panel B: step differences are effects, so a symmetric axis, a zero line, and pd.
step_stats <- step_draws |>
  group_by(step) |>
  summarise(med = median(difference),
            pd  = 100 * max(mean(difference > 0), mean(difference < 0))) |>
  mutate(label = sprintf("%s: [median = %.2f, pd = %.2f%%]", step, med, pd))

max_abs <- max(abs(range(step_draws$difference)))

panel_b <- ggplot(step_draws, aes(x = difference, y = 0, fill = step, colour = step)) +
  stat_slab(alpha = 0.50) +
  stat_pointinterval(point_interval = "median_hdi", .width = hdi_width, point_size = 2) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.7) +
  # Median lines stop at the slab tops (y = 1) so they do not cross the labels above.
  geom_segment(data = step_stats, aes(x = med, xend = med, y = 0, yend = 1, colour = step),
               linetype = "dashed", linewidth = 0.4, show.legend = FALSE) +
  geom_text(data = step_stats, aes(x = -max_abs, y = Inf, label = label, colour = step),
            hjust = 0, vjust = seq(1.4, by = 1.3, length.out = nrow(step_stats)),
            size = 3, show.legend = FALSE) +
  scale_fill_manual(values = step_pal, guide = guide_legend(override.aes = list(alpha = 0.7))) +
  scale_colour_manual(values = step_pal, guide = "none") +
  posterior_theme +
  labs(x = paste0("Step difference, stronger - weaker (", scale_label, ")"), fill = "Step") +
  coord_cartesian(xlim = c(-max_abs, max_abs), ylim = c(0, 1.3), clip = "off")

p_final <- (panel_a / panel_b) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

plot_name <- "05_posterior_h1"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = 10, height = 8, dpi = 300, bg = "white")
