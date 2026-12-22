# reads: artifacts/05_level_draws.rds, artifacts/05_step_draws.rds
# writes: output/06_posterior_h2.pdf, output/06_posterior_h2.png

#### PLOT POSTERIORS: TRACKING DRIFTS AND STEPS ####

level_draws <- readRDS(file.path(artifacts_dir, "05_level_draws.rds"))
step_draws  <- readRDS(file.path(artifacts_dir, "05_step_draws.rds"))

# Okabe-Ito: warm colours for negative valence, cool colours for positive (as in H1).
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

# Panel A: group-level tracking drifts (not effects: no zero line, no pd).
level_stats <- level_draws |>
  group_by(valence_level) |>
  summarise(med = median(v)) |>
  mutate(label = sprintf("%s: [median = %.2f]", valence_level, med))

r         <- range(level_draws$v)
level_lim <- c(r[1] - 0.20 * diff(r), r[2] + 0.20 * diff(r))

panel_a <- ggplot(level_draws, aes(x = v, y = 0, fill = valence_level, colour = valence_level)) +
  stat_slab(alpha = 0.50) +
  stat_pointinterval(point_interval = "median_hdi", .width = hdi_width, point_size = 2) +
  geom_text(data = level_stats, aes(x = level_lim[1], y = Inf, label = label, colour = valence_level),
            hjust = 0, vjust = seq(1.4, by = 1.3, length.out = nrow(level_stats)),
            size = 3, show.legend = FALSE) +
  scale_fill_manual(values = level_pal, guide = guide_legend(override.aes = list(alpha = 0.7))) +
  scale_colour_manual(values = level_pal, guide = "none") +
  posterior_theme +
  labs(x = "Group-level drift rate v of the tracking accumulator", fill = "Valence level") +
  coord_cartesian(xlim = level_lim, ylim = c(0, 1.3), clip = "off")

# Panel B: steps are effects: symmetric axis, zero line, ROPE band, pd.
step_stats <- step_draws |>
  group_by(step) |>
  summarise(med = median(difference),
            pd  = 100 * max(mean(difference > 0), mean(difference < 0))) |>
  mutate(label = sprintf("%s: [median = %.2f, pd = %.2f%%]", step, med, pd))

max_abs <- max(abs(c(range(step_draws$difference), rope)))

panel_b <- ggplot(step_draws, aes(x = difference, y = 0, fill = step, colour = step)) +
  annotate("rect", xmin = rope[1], xmax = rope[2], ymin = 0, ymax = 1, fill = "grey85", alpha = 0.6) +
  stat_slab(alpha = 0.50) +
  stat_pointinterval(point_interval = "median_hdi", .width = hdi_width, point_size = 2) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.7) +
  geom_segment(data = step_stats, aes(x = med, xend = med, y = 0, yend = 1, colour = step),
               linetype = "dashed", linewidth = 0.4, show.legend = FALSE) +
  geom_text(data = step_stats, aes(x = -max_abs, y = Inf, label = label, colour = step),
            hjust = 0, vjust = seq(1.4, by = 1.3, length.out = nrow(step_stats)),
            size = 3, show.legend = FALSE) +
  scale_fill_manual(values = step_pal, guide = guide_legend(override.aes = list(alpha = 0.7))) +
  scale_colour_manual(values = step_pal, guide = "none") +
  posterior_theme +
  labs(x = paste0("Drift step, stronger - weaker (grey band = ROPE [", rope[1], ", ", rope[2], "])"),
       fill = "Step") +
  coord_cartesian(xlim = c(-max_abs, max_abs), ylim = c(0, 1.3), clip = "off")

p_final <- (panel_a / panel_b) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

plot_name <- "06_posterior_h2"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = 10, height = 8, dpi = 300, bg = "white")
